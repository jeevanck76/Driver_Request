import 'package:driver_request_user/features/auth/providers/auth_provider.dart';
import 'package:driver_request_user/features/auth/screens/login_screen.dart';
import 'package:driver_request_user/features/profile/providers/profile_provider.dart';
import 'package:driver_request_user/features/ride_request/providers/ride_request_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      if (authProvider.phoneNumber != null) {
        profileProvider.fetchProfile(authProvider.phoneNumber!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            onPressed: () => _showLogoutDialog(context),
            icon: const Icon(Icons.logout_rounded, color: Colors.red),
          ),
        ],
      ),
      body: profileProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : profileProvider.userData == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline_rounded, size: 60, color: Colors.red[300]),
                        const SizedBox(height: 16),
                        Text(
                          profileProvider.error ?? 'Profile not found',
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            final auth = Provider.of<AuthProvider>(context, listen: false);
                            if (auth.phoneNumber != null) {
                              profileProvider.fetchProfile(auth.phoneNumber!);
                            }
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Retry Connection'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Center(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                              ),
                              child: const CircleAvatar(
                                radius: 50,
                                backgroundColor: Color(0xFF1A1A1A),
                                child: Icon(Icons.person_rounded, size: 50, color: Color(0xFFD4AF37)),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              profileProvider.userData!['name'] ?? 'N/A',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              profileProvider.userData!['email'] ?? 'N/A',
                              style: TextStyle(color: Colors.grey[500], fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 48),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeader('ACCOUNT INFORMATION'),
                            const SizedBox(height: 24),
                            _buildInfoTile(
                              icon: Icons.phone_iphone_rounded,
                              label: 'Phone Number',
                              value: profileProvider.userData!['phoneNumber'] ?? 'N/A',
                            ),
                            _buildDivider(),
                            _buildInfoTile(
                              icon: Icons.cake_outlined,
                              label: 'Date of Birth',
                              value: profileProvider.userData!['dob'] ?? 'N/A',
                            ),
                            _buildDivider(),
                            _buildInfoTile(
                              icon: Icons.verified_user_outlined,
                              label: 'Account Status',
                              value: 'Verified',
                              trailing: const Icon(Icons.check_circle, color: Colors.green, size: 20),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 60),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: OutlinedButton(
                          onPressed: () => _showLogoutDialog(context),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.red[300]!),
                            foregroundColor: Colors.red,
                            minimumSize: const Size(double.infinity, 56),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[400], letterSpacing: 1.5),
    );
  }

  Widget _buildInfoTile({required IconData icon, required String label, required String value, Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.black87, size: 20),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500)),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 64, top: 8, bottom: 8),
      child: Divider(color: Colors.grey[100]),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Clear other providers state
              Provider.of<RideRequestProvider>(context, listen: false).clear();
              Provider.of<ProfileProvider>(context, listen: false).clear();
              
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (mounted) {
                // Pop all routes to return to the root (which main.dart controls)
                // Since state is cleared, main.dart will rebuild and show LoginScreen automatically
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
