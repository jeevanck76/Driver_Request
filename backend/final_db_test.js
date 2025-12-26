require('dotenv').config();
const { Client } = require('pg');

async function finalConnectionTest() {
    console.log('='.repeat(60));
    console.log('  FINAL DATABASE CONNECTION TEST');
    console.log('='.repeat(60));

    const connectionString = process.env.DATABASE_URL;
    console.log('\nConnection String (masked):', connectionString.replace(/:[^:]*@/, ':****@'));

    const client = new Client({ connectionString });

    try {
        console.log('\n📡 Connecting to PostgreSQL...');
        await client.connect();
        console.log('✅ Successfully connected!\n');

        // Get database info
        const dbInfo = await client.query(`
      SELECT 
        current_user as user,
        current_database() as database,
        version() as version
    `);

        console.log('📊 Database Information:');
        console.log('  User:', dbInfo.rows[0].user);
        console.log('  Database:', dbInfo.rows[0].database);
        console.log('  Version:', dbInfo.rows[0].version.split('\n')[0]);

        // Check for tables
        const tables = await client.query(`
      SELECT table_name, 
             (SELECT COUNT(*) FROM information_schema.columns 
              WHERE table_schema = 'public' 
              AND information_schema.columns.table_name = tables.table_name) as column_count
      FROM information_schema.tables tables
      WHERE table_schema = 'public'
      ORDER BY table_name
    `);

        console.log('\n📋 Database Tables:');
        if (tables.rows.length === 0) {
            console.log('  No tables found (database is empty)');
        } else {
            tables.rows.forEach(row => {
                console.log(`  - ${row.table_name} (${row.column_count} columns)`);
            });
        }

        // Check for users
        const users = await client.query(`
      SELECT usename, usecreatedb, usesuper
      FROM pg_user
      WHERE usename IN ('postgres', 'driver_app_user')
      ORDER BY usename
    `);

        console.log('\n👥 Database Users:');
        users.rows.forEach(user => {
            const badges = [];
            if (user.usesuper) badges.push('SUPERUSER');
            if (user.usecreatedb) badges.push('CREATEDB');
            console.log(`  - ${user.usename} ${badges.length > 0 ? '[' + badges.join(', ') + ']' : ''}`);
        });

        await client.end();

        console.log('\n' + '='.repeat(60));
        console.log('  ✅ DATABASE CONNECTION TEST PASSED!');
        console.log('='.repeat(60));
        console.log('\n💡 Your backend is ready to use this database connection.');
        console.log('   You may need to restart your backend server to pick up the new .env settings.\n');

    } catch (err) {
        console.log('\n' + '='.repeat(60));
        console.log('  ❌ DATABASE CONNECTION TEST FAILED!');
        console.log('='.repeat(60));
        console.error('\nError:', err.message);
        process.exit(1);
    }
}

finalConnectionTest();
