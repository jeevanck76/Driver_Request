const http = require('http');

async function testEndpoints() {
    console.log('='.repeat(60));
    console.log('Testing All Backend Endpoints');
    console.log('='.repeat(60));

    // Test 1: Health check
    console.log('\n### Test 1: Server Health Check');
    await makeRequest('GET', '/');

    // Test 2: Check existing user
    console.log('\n### Test 2: Check Existing User (9876543210)');
    await makeRequest('GET', '/api/users/%2B919876543210');

    // Test 3: Create new user profile
    console.log('\n### Test 3: Create New User (Test User)');
    await makeRequest('POST', '/api/users/profile', {
        phoneNumber: '+911234567890',
        name: 'Test User',
        email: 'test@example.com',
        dob: '1990-01-01'
    });

    // Test 4: Get rides for existing user
    console.log('\n### Test 4: Get Rides for 9876543210');
    await makeRequest('GET', '/api/requests/%2B919876543210');

    // Test 5: Create ride request
    console.log('\n### Test 5: Create Ride Request');
    await makeRequest('POST', '/api/requests', {
        phoneNumber: '+919876543210',
        pickup: 'Test Pickup',
        destination: 'Test Destination',
        carType: 'Sedan',
        notes: 'Test ride'
    });

    console.log('\n' + '='.repeat(60));
    console.log('All Tests Complete!');
    console.log('='.repeat(60));
}

function makeRequest(method, path, body = null) {
    return new Promise((resolve) => {
        const options = {
            hostname: 'localhost',
            port: 5000,
            path: path,
            method: method,
            headers: body ? { 'Content-Type': 'application/json' } : {}
        };

        const req = http.request(options, (res) => {
            let data = '';
            res.on('data', chunk => data += chunk);
            res.on('end', () => {
                console.log(`Status: ${res.statusCode}`);
                try {
                    const json = JSON.parse(data);
                    console.log('Response:', JSON.stringify(json, null, 2).substring(0, 200));
                } catch (e) {
                    console.log('Response:', data.substring(0, 200));
                }
                console.log(res.statusCode === 200 || res.statusCode === 201 ? '✅ SUCCESS' : '❌ FAILED');
                resolve();
            });
        });

        req.on('error', (err) => {
            console.log('❌ Error:', err.message);
            resolve();
        });

        if (body) {
            req.write(JSON.stringify(body));
        }
        req.end();
    });
}

testEndpoints();
