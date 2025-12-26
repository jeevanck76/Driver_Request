require('dotenv').config();
const { Pool } = require('pg');

const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
});

async function testConnection() {
    try {
        console.log('Testing database connection...');
        console.log('Connection string:', process.env.DATABASE_URL.replace(/:[^:]*@/, ':****@')); // Hide password

        const client = await pool.connect();
        console.log('✅ Successfully connected to PostgreSQL!');

        // Test a simple query
        const result = await client.query('SELECT current_database(), current_user, version()');
        console.log('\n📊 Database Info:');
        console.log('  Database:', result.rows[0].current_database);
        console.log('  User:', result.rows[0].current_user);
        console.log('  Version:', result.rows[0].version.split('\n')[0]);

        // Check if tables exist
        const tablesResult = await client.query(`
      SELECT table_name 
      FROM information_schema.tables 
      WHERE table_schema = 'public'
      ORDER BY table_name
    `);

        console.log('\n📋 Tables in database:');
        if (tablesResult.rows.length === 0) {
            console.log('  No tables found');
        } else {
            tablesResult.rows.forEach(row => {
                console.log('  -', row.table_name);
            });
        }

        client.release();
        await pool.end();

        console.log('\n✅ Database connection test completed successfully!');
        process.exit(0);
    } catch (err) {
        console.error('❌ Database connection failed:');
        console.error('Error:', err.message);
        console.error('\nFull error:', err);
        process.exit(1);
    }
}

testConnection();
