const express = require('express');
const { Sequelize, Op } = require('sequelize');
const cors = require('cors');
const bodyParser = require('body-parser');
require('dotenv').config();

const fs = require('fs');
const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(bodyParser.json());

// Request logger
app.use((req, res, next) => {
    console.log(`${new Date().toISOString()} - ${req.method} ${req.url}`);
    next();
});

// PostgreSQL Connection
const sequelize = require('./config/database');
const User = require('./models/User');
const RideRequest = require('./models/RideRequest');

// Test database connection and sync models
sequelize.authenticate()
    .then(() => {
        console.log('PostgreSQL connected successfully');
        // Sync models (creates tables if they don't exist)
        // In production, use migrations instead
        return sequelize.sync({ alter: false });
    })
    .then(() => console.log('Database models synced'))
    .catch(err => console.log('Database connection error:', err));

// Helper: Normalize Phone Number
const normalizePhone = (phone) => {
    let cleaned = phone.replace(/[\s\-\(\)]+/g, '');
    if (cleaned.startsWith('+')) return cleaned;
    if (cleaned.length === 10) return '+91' + cleaned;
    if (cleaned.length === 12 && cleaned.startsWith('91')) return '+' + cleaned;
    return cleaned.startsWith('+') ? cleaned : '+' + cleaned;
};

// Helper: Robust user lookup
const findUserByPhone = async (phone) => {
    const normalized = normalizePhone(phone);

    // 1. Precise match
    let user = await User.findOne({ where: { phoneNumber: normalized } });
    if (user) return user;

    // 2. Match without + prefix
    const withoutPlus = normalized.replace('+', '');
    user = await User.findOne({ where: { phoneNumber: withoutPlus } });
    if (user) return user;

    // 3. Match by last 10 digits
    const last10 = normalized.slice(-10);
    user = await User.findOne({
        where: {
            phoneNumber: {
                [Op.like]: `%${last10}`
            }
        }
    });
    return user;
};

// Routes
app.get('/', (req, res) => {
    res.json({ message: 'Driver App Backend is running' });
});

app.get('/api/debug/users', async (req, res) => {
    try {
        const users = await User.findAll();
        res.json(users);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// 1. Check if user exists / Get Profile
app.get('/api/users/:phoneNumber', async (req, res) => {
    try {
        const { phoneNumber } = req.params;
        const user = await findUserByPhone(phoneNumber);

        if (!user) {
            return res.json({ exists: false });
        }

        res.json({ exists: true, user });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// 2. Save/Update Profile
app.post('/api/users/profile', async (req, res) => {
    try {
        const { phoneNumber, name, email, dob } = req.body;
        const normalized = normalizePhone(phoneNumber);

        let user = await findUserByPhone(phoneNumber);

        if (user) {
            // Update existing user
            user.name = name;
            user.email = email;
            user.dob = dob;
            user.isProfileComplete = true;
            await user.save();
        } else {
            // Create new user
            user = await User.create({
                phoneNumber: normalized,
                name,
                email,
                dob,
                isProfileComplete: true
            });
        }

        res.json({ message: 'Profile saved successfully', user });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// 3. Post Ride Request
app.post('/api/requests', async (req, res) => {
    try {
        const { phoneNumber, pickup, destination, carType, notes } = req.body;
        const user = await findUserByPhone(phoneNumber);

        if (!user) {
            return res.status(404).json({ error: 'User not found' });
        }

        const newRequest = await RideRequest.create({
            userId: user.id,
            phoneNumber: user.phoneNumber,
            pickup,
            destination,
            carType,
            notes,
            status: 'pending'
        });

        res.json({ message: 'Request created successfully', request: newRequest });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// 4. Get User's Ride Requests
app.get('/api/requests/:phoneNumber', async (req, res) => {
    try {
        const { phoneNumber } = req.params;
        const user = await findUserByPhone(phoneNumber);

        if (!user) {
            return res.status(404).json({ error: 'User not found' });
        }

        const requests = await RideRequest.findAll({
            where: { userId: user.id },
            order: [['created_at', 'DESC']]
        });

        res.json(requests);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// 5. Delete Ride Request
app.delete('/api/requests/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const deleted = await RideRequest.destroy({
            where: { id }
        });

        if (deleted) {
            res.json({ message: 'Request deleted successfully' });
        } else {
            res.status(404).json({ error: 'Request not found' });
        }
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.listen(PORT, '0.0.0.0', () => {
    const os = require('os');
    const networkInterfaces = os.networkInterfaces();
    console.log(`Server running on port ${PORT}`);
    console.log('Available at:');
    console.log(`- Local: http://localhost:${PORT}`);

    Object.keys(networkInterfaces).forEach((interfaceName) => {
        networkInterfaces[interfaceName].forEach((details) => {
            if (details.family === 'IPv4') {
                console.log(`- Network: http://${details.address}:${PORT}`);
            }
        });
    });
});
