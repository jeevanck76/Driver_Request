import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:driver_request_user/features/auth/providers/auth_provider.dart';
import 'package:driver_request_user/features/ride_request/providers/ride_request_provider.dart';
import 'package:driver_request_user/features/ride_request/screens/create_request_screen.dart';
import 'package:driver_request_user/features/profile/screens/profile_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final phone = Provider.of<AuthProvider>(context, listen: false).phoneNumber;
      if (phone != null) {
        Provider.of<RideRequestProvider>(context, listen: false).fetchRequests(phone);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rideProvider = Provider.of<RideRequestProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Driver Request'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (authProvider.phoneNumber != null) {
            await rideProvider.fetchRequests(authProvider.phoneNumber!);
          }
        },
        child: rideProvider.isLoading && rideProvider.requests.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : rideProvider.requests.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: rideProvider.requests.length,
                    itemBuilder: (context, index) {
                      final request = rideProvider.requests[index];
                      return _buildRequestCard(request);
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateRequestScreen())),
        label: const Text('New Request', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add_rounded),
        backgroundColor: const Color(0xFFD4AF37),
        foregroundColor: Colors.black,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_car_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No requests found', style: TextStyle(color: Colors.grey[500], fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Your chauffeured rides will appear here', style: TextStyle(color: Colors.grey[400])),
        ],
      ),
    );
  }

  Widget _buildRequestCard(dynamic request) {
    final date = DateFormat('MMM dd, hh:mm a').format(request.createdAt);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.grey[200]!)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(date, style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.bold)),
                _buildStatusChip(request.status),
              ],
            ),
            const SizedBox(height: 20),
            _buildLocationRow(Icons.radio_button_checked, Colors.green, request.pickup),
            Padding(
              padding: const EdgeInsets.only(left: 11, top: 4, bottom: 4),
              child: Align(alignment: Alignment.centerLeft, child: Container(width: 1, height: 20, color: Colors.grey[300])),
            ),
            _buildLocationRow(Icons.location_on, Colors.red, request.destination),
            const Divider(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.directions_car, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(request.carType, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                  onPressed: () async {
                    final provider = Provider.of<RideRequestProvider>(context, listen: false);
                    final success = await provider.deleteRequest(request.id);
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Request deleted')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to delete request')),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationRow(IconData icon, Color color, String address) {
    return Row(
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 16),
        Expanded(child: Text(address, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'pending': color = Colors.orange; break;
      case 'accepted': color = Colors.blue; break;
      case 'completed': color = Colors.green; break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }
}
