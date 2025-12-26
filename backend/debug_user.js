const { Client } = require('pg');
require('dotenv').config();

async function debugUser() {
    const client = new Client({ connectionString: process.env.DATABASE_URL });

    try {
        await client.connect();
        console.log('✅ Connected to database\n');

        // First, check the table structure
        console.log('=== USERS TABLE STRUCTURE ===');
        const userColumns = await client.query(`
      SELECT column_name, data_type 
      FROM information_schema.columns 
      WHERE table_name = 'users'
      ORDER BY ordinal_position
    `);
        console.log('Columns:', userColumns.rows.map(r => r.column_name).join(', '));

        // Check all users
        console.log('\n=== ALL USERS IN DATABASE ===');
        const allUsers = await client.query('SELECT * FROM users ORDER BY created_at DESC');

        if (allUsers.rows.length === 0) {
            console.log('⚠️  No users found in database!');
        } else {
            allUsers.rows.forEach((user, idx) => {
                console.log(`\n${idx + 1}. User ID: ${user.id}`);
                console.log(`   Phone: ${user.phone_number}`);
                console.log(`   Name: ${user.name || 'Not set'}`);
                console.log(`   Email: ${user.email || 'Not set'}`);
                console.log(`   Profile Complete: ${user.is_profile_complete}`);
                console.log(`   Created: ${user.created_at}`);
            });
        }

        // Check for the specific user
        console.log('\n\n=== SEARCHING FOR 9876543210 ===');
        const searchPatterns = [
            '9876543210',
            '+919876543210',
            '919876543210'
        ];

        for (const pattern of searchPatterns) {
            const result = await client.query(
                'SELECT * FROM users WHERE phone_number LIKE $1',
                [`%${pattern}%`]
            );

            if (result.rows.length > 0) {
                console.log(`\n✅ Found user with pattern "${pattern}":`);
                result.rows.forEach(user => {
                    console.log(`   ID: ${user.id}`);
                    console.log(`   Phone: ${user.phone_number}`);
                    console.log(`   Name: ${user.name}`);
                    console.log(`   Email: ${user.email}`);
                    console.log(`   Profile Complete: ${user.is_profile_complete}`);
                });
            } else {
                console.log(`❌ No user found with pattern: ${pattern}`);
            }
        }

        // Check ride requests table structure
        console.log('\n\n=== RIDE_REQUESTS TABLE STRUCTURE ===');
        const requestColumns = await client.query(`
      SELECT column_name, data_type 
      FROM information_schema.columns 
      WHERE table_name = 'ride_requests'
      ORDER BY ordinal_position
    `);
        if (requestColumns.rows.length > 0) {
            console.log('Columns:', requestColumns.rows.map(r => r.column_name).join(', '));

            // Check ride requests
            console.log('\n=== ALL RIDE REQUESTS ===');
            const requests = await client.query('SELECT * FROM ride_requests ORDER BY created_at DESC');

            if (requests.rows.length === 0) {
                console.log('⚠️  No ride requests found in database!');
            } else {
                requests.rows.forEach((req, idx) => {
                    console.log(`\n${idx + 1}. Request ID: ${req.id}`);
                    console.log(`   User ID: ${req.user_id}`);
                    console.log(`   Phone: ${req.phone_number}`);
                    console.log(`   Pickup: ${req.pickup}`);
                    console.log(`   Destination: ${req.destination}`);
                    console.log(`   Status: ${req.status}`);
                    console.log(`   Created: ${req.created_at}`);
                });
            }
        } else {
            console.log('⚠️  ride_requests table does not exist!');
        }

        await client.end();

    } catch (err) {
        console.error('❌ Error:', err.message);
        console.error(err);
    }
}

debugUser();
