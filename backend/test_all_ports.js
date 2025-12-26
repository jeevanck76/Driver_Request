const { Client } = require('pg');

async function testMultiplePorts() {
    const ports = [5432, 5433, 5434];
    const passwords = ['postgres', 'jeevan', 'jeevan123', 'admin', ''];

    console.log('Testing PostgreSQL connections on different ports...\n');

    for (const port of ports) {
        console.log(`\n=== Testing PORT ${port} ===`);

        for (const password of passwords) {
            const client = new Client({
                host: '127.0.0.1',
                port: port,
                database: 'postgres', // Try default database first
                user: 'postgres',
                password: password
            });

            try {
                await client.connect();
                console.log(`✅ Port ${port} - Password "${password}" WORKS!`);

                // Get version info
                const versionResult = await client.query('SELECT version()');
                const version = versionResult.rows[0].version;
                console.log(`   PostgreSQL Version: ${version.split(',')[0]}`);

                // Check for driver_app database
                const dbResult = await client.query(`
          SELECT datname FROM pg_database WHERE datname = 'driver_app'
        `);

                if (dbResult.rows.length > 0) {
                    console.log(`   ✅ driver_app database EXISTS on this instance!`);

                    // Test connection to driver_app
                    await client.end();

                    const appClient = new Client({
                        host: '127.0.0.1',
                        port: port,
                        database: 'driver_app',
                        user: 'postgres',
                        password: password
                    });

                    try {
                        await appClient.connect();
                        console.log(`   ✅ Can connect to driver_app database!`);

                        // Check for driver_app_user
                        const userResult = await appClient.query(`
              SELECT usename FROM pg_user WHERE usename = 'driver_app_user'
            `);

                        if (userResult.rows.length > 0) {
                            console.log(`   ✅ driver_app_user EXISTS!`);
                            console.log(`\n   🎯 CORRECT CONNECTION STRING:`);
                            console.log(`   DATABASE_URL=postgres://postgres:${password}@127.0.0.1:${port}/driver_app`);
                        } else {
                            console.log(`   ⚠️  driver_app_user does NOT exist on this instance`);
                        }

                        await appClient.end();
                    } catch (err) {
                        console.log(`   ❌ Cannot connect to driver_app: ${err.message}`);
                    }
                } else {
                    console.log(`   ⚠️  driver_app database does NOT exist on this instance`);
                }

                await client.end();
                break; // Found working password for this port
            } catch (err) {
                // Silent fail, try next password
            }
        }
    }

    console.log('\n--- Test Complete ---');
}

testMultiplePorts().catch(console.error);
