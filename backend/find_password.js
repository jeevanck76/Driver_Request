const { Client } = require('pg');

async function testMultiplePasswords() {
    const passwords = [
        'postgres',    // Default
        'jeevan',      // From your .env
        'jeevan123',   // What we set for driver_app_user
        'admin',       // Common default
        'password',    // Common default
        '',            // Empty password
    ];

    console.log('Testing postgres user with different passwords...\n');

    for (const password of passwords) {
        const client = new Client({
            host: '127.0.0.1',
            port: 5432,
            database: 'driver_app',
            user: 'postgres',
            password: password
        });

        try {
            await client.connect();
            console.log(`✅ SUCCESS! Password for postgres user is: "${password}"`);
            await client.end();

            // Now test if driver_app_user exists and what password it has
            console.log('\n---\nNow testing driver_app_user...\n');

            for (const pwd of passwords) {
                const appClient = new Client({
                    host: '127.0.0.1',
                    port: 5432,
                    database: 'driver_app',
                    user: 'driver_app_user',
                    password: pwd
                });

                try {
                    await appClient.connect();
                    console.log(`✅ SUCCESS! Password for driver_app_user is: "${pwd}"`);
                    await appClient.end();
                    break;
                } catch (err) {
                    console.log(`❌ driver_app_user with password "${pwd}": ${err.message.substring(0, 50)}`);
                }
            }

            return;
        } catch (err) {
            console.log(`❌ Password "${password}": ${err.message.substring(0, 50)}`);
        }
    }

    console.log('\n⚠️  None of the common passwords worked.');
    console.log('You may need to:');
    console.log('1. Check what password you set during PostgreSQL installation');
    console.log('2. Reset the postgres password using PostgreSQL Service Manager');
    console.log('3. Or connect via Windows authentication if available');
}

testMultiplePasswords();
