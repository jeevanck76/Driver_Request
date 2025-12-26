require('dotenv').config();
const { Client } = require('pg');

async function testConnection() {
    const connectionString = process.env.DATABASE_URL;
    console.log('Testing connection with:', connectionString.replace(/:[^:]*@/, ':****@'));

    const client = new Client({ connectionString });

    try {
        await client.connect();
        console.log('✅ Connection successful!');

        const res = await client.query('SELECT current_user, current_database()');
        console.log('Current user:', res.rows[0].current_user);
        console.log('Current database:', res.rows[0].current_database);

        await client.end();
    } catch (err) {
        console.error('❌ Connection failed!');
        console.error('Error code:', err.code);
        console.error('Error message:', err.message);
        console.error('\nPossible causes:');
        console.error('1. Incorrect password for driver_app_user');
        console.error('2. User doesn\'t have LOGIN privilege');
        console.error('3. pg_hba.conf authentication settings');
        process.exit(1);
    }
}

testConnection();
