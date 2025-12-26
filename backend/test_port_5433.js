const { Client } = require('pg');

async function testPort5433() {
    const passwords = ['jeevan', 'jeevan123', 'postgres', ''];

    console.log('Testing port 5433 specifically...\n');

    for (const password of passwords) {
        console.log(`Testing password: "${password}"`);

        const client = new Client({
            host: '127.0.0.1',
            port: 5433,
            database: 'driver_app',
            user: 'postgres',
            password: password
        });

        try {
            await client.connect();
            console.log(`\n✅✅✅ SUCCESS! Port 5433 works with password: "${password}"`);

            const version = await client.query('SELECT version()');
            console.log(`PostgreSQL Version: ${version.rows[0].version.split('\n')[0]}`);

            const userCheck = await client.query(`SELECT usename FROM pg_user WHERE usename = 'driver_app_user'`);
            if (userCheck.rows.length > 0) {
                console.log(`✅ driver_app_user exists!`);
            }

            console.log(`\n🎯 CORRECT .env setting:`);
            console.log(`DATABASE_URL=postgres://postgres:${password}@127.0.0.1:5433/driver_app\n`);

            await client.end();
            return;
        } catch (err) {
            console.log(`   ❌ Failed: ${err.message.substring(0, 60)}`);
        }
    }
}

testPort5433();
