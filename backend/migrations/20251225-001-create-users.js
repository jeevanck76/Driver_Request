'use strict';

module.exports = {
    up: async (queryInterface, Sequelize) => {
        await queryInterface.createTable('users', {
            id: {
                type: Sequelize.INTEGER,
                primaryKey: true,
                autoIncrement: true,
                allowNull: false
            },
            phoneNumber: {
                type: Sequelize.STRING(20),
                allowNull: false,
                unique: true,
                field: 'phone_number'
            },
            name: {
                type: Sequelize.STRING(255),
                allowNull: true
            },
            email: {
                type: Sequelize.STRING(255),
                allowNull: true
            },
            dob: {
                type: Sequelize.STRING(50),
                allowNull: true
            },
            isProfileComplete: {
                type: Sequelize.BOOLEAN,
                defaultValue: false,
                field: 'is_profile_complete'
            },
            createdAt: {
                type: Sequelize.DATE,
                allowNull: false,
                defaultValue: Sequelize.literal('CURRENT_TIMESTAMP'),
                field: 'created_at'
            },
            updatedAt: {
                type: Sequelize.DATE,
                allowNull: false,
                defaultValue: Sequelize.literal('CURRENT_TIMESTAMP'),
                field: 'updated_at'
            }
        });

        // Add index on phoneNumber for faster lookups
        await queryInterface.addIndex('users', ['phone_number'], {
            name: 'users_phone_number_idx'
        });
    },

    down: async (queryInterface, Sequelize) => {
        await queryInterface.dropTable('users');
    }
};
