// Test PostgreSQL connection
require('dotenv').config();
const { Sequelize } = require('sequelize');

const sequelize = new Sequelize(process.env.DATABASE_URL, {
    dialect: 'postgres',
    logging: console.log
});

async function testConnection() {
    try {
        await sequelize.authenticate();
        console.log('✅ Connection has been established successfully.');
        console.log('Database:', process.env.DATABASE_URL);
        await sequelize.close();
    } catch (error) {
        console.error('❌ Unable to connect to the database:');
        console.error('Error:', error.message);
        console.error('\nFull error:', error);
    }
}

testConnection();
