const http = require('http');

// Test if backend can fetch rides for user +919876543210
async function testRideLoading() {
    const phoneNumbers = [
        '+919876543210',
        '9876543210',
        '919876543210'
    ];

    console.log('Testing Ride Request Loading...\n');

    for (const phone of phoneNumbers) {
        const encodedPhone = encodeURIComponent(phone);
        console.log(`\nTesting with phone: ${phone}`);
        console.log(`Encoded: ${encodedPhone}`);

        const options = {
            hostname: 'localhost',
            port: 5000,
            path: `/api/requests/${encodedPhone}`,
            method: 'GET'
        };

        await new Promise((resolve) => {
            const req = http.request(options, (res) => {
                let data = '';
                res.on('data', chunk => data += chunk);
                res.on('end', () => {
                    console.log(`Status: ${res.statusCode}`);
                    try {
                        const parsed = JSON.parse(data);
                        if (Array.isArray(parsed)) {
                            console.log(`✅ Found ${parsed.length} ride request(s)`);
                            parsed.forEach((ride, idx) => {
                                console.log(`  ${idx + 1}. ${ride.pickup} → ${ride.destination} [${ride.status}]`);
                            });
                        } else {
                            console.log('Response:', data);
                        }
                    } catch (e) {
                        console.log('Response:', data);
                    }
                    resolve();
                });
            });

            req.on('error', (err) => {
                console.log('❌ Error:', err.message);
                resolve();
            });

            req.end();
        });
    }

    console.log('\n' + '='.repeat(60));
}

testRideLoading();
