require('dotenv').config();
const { Client } = require('pg');

async function testBothUsers() {
    // Test with postgres user
    console.log('Testing connection with postgres user...');
    const postgresClient = new Client({
        connectionString: 'postgres://postgres:jeevan@127.0.0.1:5432/driver_app'
    });

    try {
        await postgresClient.connect();
        console.log('✅ postgres user: Connection successful!');
        const res = await postgresClient.query('SELECT current_user, current_database()');
        console.log('   User:', res.rows[0].current_user);
        console.log('   Database:', res.rows[0].current_database);
        await postgresClient.end();
    } catch (err) {
        console.error('❌ postgres user failed:', err.message);
    }

    console.log('\n---\n');

    // Test with driver_app_user
    console.log('Testing connection with driver_app_user...');
    const appClient = new Client({
        connectionString: process.env.DATABASE_URL
    });

    try {
        await appClient.connect();
        console.log('✅ driver_app_user: Connection successful!');
        const res = await appClient.query('SELECT current_user, current_database()');
        console.log('   User:', res.rows[0].current_user);
        console.log('   Database:', res.rows[0].current_database);
        await appClient.end();
    } catch (err) {
        console.error('❌ driver_app_user failed:', err.message);
        console.error('   Error code:', err.code);
    }
}

testBothUsers();
