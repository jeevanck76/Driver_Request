'use strict';

module.exports = {
    up: async (queryInterface, Sequelize) => {
        await queryInterface.createTable('ride_requests', {
            id: {
                type: Sequelize.INTEGER,
                primaryKey: true,
                autoIncrement: true,
                allowNull: false
            },
            userId: {
                type: Sequelize.INTEGER,
                allowNull: false,
                references: {
                    model: 'users',
                    key: 'id'
                },
                onUpdate: 'CASCADE',
                onDelete: 'CASCADE',
                field: 'user_id'
            },
            phoneNumber: {
                type: Sequelize.STRING(20),
                allowNull: false,
                field: 'phone_number'
            },
            pickup: {
                type: Sequelize.STRING(500),
                allowNull: false
            },
            destination: {
                type: Sequelize.STRING(500),
                allowNull: false
            },
            carType: {
                type: Sequelize.STRING(100),
                allowNull: false,
                field: 'car_type'
            },
            notes: {
                type: Sequelize.TEXT,
                allowNull: true
            },
            status: {
                type: Sequelize.ENUM('pending', 'accepted', 'completed', 'cancelled'),
                defaultValue: 'pending',
                allowNull: false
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

        // Add indexes for better query performance
        await queryInterface.addIndex('ride_requests', ['user_id'], {
            name: 'ride_requests_user_id_idx'
        });

        await queryInterface.addIndex('ride_requests', ['phone_number'], {
            name: 'ride_requests_phone_number_idx'
        });

        await queryInterface.addIndex('ride_requests', ['status'], {
            name: 'ride_requests_status_idx'
        });
    },

    down: async (queryInterface, Sequelize) => {
        await queryInterface.dropTable('ride_requests');
    }
};
