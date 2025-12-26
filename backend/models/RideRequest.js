const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');

const RideRequest = sequelize.define('RideRequest', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    userId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        references: {
            model: 'users',
            key: 'id'
        },
        field: 'user_id'
    },
    phoneNumber: {
        type: DataTypes.STRING(20),
        allowNull: false,
        field: 'phone_number'
    },
    pickup: {
        type: DataTypes.STRING(500),
        allowNull: false
    },
    destination: {
        type: DataTypes.STRING(500),
        allowNull: false
    },
    carType: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'car_type'
    },
    notes: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    status: {
        type: DataTypes.ENUM('pending', 'accepted', 'completed', 'cancelled'),
        defaultValue: 'pending',
        allowNull: false
    }
}, {
    tableName: 'ride_requests',
    timestamps: true,
    underscored: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at'
});

// Define associations
RideRequest.belongsTo(User, { foreignKey: 'userId', as: 'user' });
User.hasMany(RideRequest, { foreignKey: 'userId', as: 'rideRequests' });

module.exports = RideRequest;
