const http = require('http');

async function testAPI(method, path, body = null) {
    return new Promise((resolve, reject) => {
        const options = {
            hostname: 'localhost',
            port: 5000,
            path: path,
            method: method,
            headers: {
                'Content-Type': 'application/json'
            }
        };

        const req = http.request(options, (res) => {
            let data = '';
            res.on('data', chunk => data += chunk);
            res.on('end', () => {
                console.log(`\n${method} ${path}`);
                console.log(`Status: ${res.statusCode}`);
                console.log(`Response: ${data}`);
                resolve({ status: res.statusCode, data: data });
            });
        });

        req.on('error', reject);

        if (body) {
            req.write(JSON.stringify(body));
        }
        req.end();
    });
}

async function runTests() {
    console.log('='.repeat(60));
    console.log('Testing Driver App API Endpoints');
    console.log('='.repeat(60));

    // Test 1: Check if user exists - different phone formats
    console.log('\n### TEST 1: Check User Existence ###');
    await testAPI('GET', '/api/users/9876543210');
    await testAPI('GET', '/api/users/+919876543210');
    await testAPI('GET', '/api/users/919876543210');

    // Test 2: Get all users (debug endpoint)
    console.log('\n### TEST 2: Get All Users ###');
    await testAPI('GET', '/api/debug/users');

    // Test 3: Create ride request
    console.log('\n### TEST 3: Create Ride Request ###');
    await testAPI('POST', '/api/requests', {
        phoneNumber: '+919876543210',
        pickup: 'Test Pickup Location',
        destination: 'Test Destination',
        carType: 'Sedan',
        notes: 'Test ride request'
    });

    // Test 4: Get user's ride requests
    console.log('\n### TEST 4: Get Ride Requests ###');
    await testAPI('GET', '/api/requests/+919876543210');
    await testAPI('GET', '/api/requests/9876543210');

    console.log('\n' + '='.repeat(60));
    console.log('Tests Complete');
    console.log('='.repeat(60));
}

runTests().catch(err => {
    console.error('Test error:', err);
});
