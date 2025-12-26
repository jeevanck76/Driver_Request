import 'package:driver_request_user/features/profile/providers/profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:driver_request_user/features/auth/providers/auth_provider.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final profileProvider = Provider.of<ProfileProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Compelete Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  'One last step, ${authProvider.phoneNumber}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Personal Details',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 40),
                _buildField('FULL NAME', _nameController, Icons.person_outline_rounded, 'John Doe'),
                const SizedBox(height: 24),
                _buildField('EMAIL ADDRESS', _emailController, Icons.email_outlined, 'john@example.com'),
                const SizedBox(height: 24),
                _buildField('DATE OF BIRTH', _dobController, Icons.cake_outlined, 'DD/MM/YYYY'),
                const SizedBox(height: 48),
                if (profileProvider.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(profileProvider.error!, style: const TextStyle(color: Colors.red)),
                  ),
                ElevatedButton(
                  onPressed: profileProvider.isLoading
                      ? null
                      : () async {
                          if (_nameController.text.isNotEmpty && _emailController.text.isNotEmpty) {
                            final success = await profileProvider.saveProfile(
                              phoneNumber: authProvider.phoneNumber!,
                              name: _nameController.text,
                              email: _emailController.text,
                              dob: _dobController.text,
                            );
                            if (success) {
                              await authProvider.loadSession(); // This will trigger navigation to Home
                            } else {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(profileProvider.error ?? "Registration failed. Please try again."),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          } else {
                             ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please fill in all fields')),
                            );
                          }
                        },
                  child: profileProvider.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Create Account'),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20),
            hintText: hint,
          ),
        ),
      ],
    );
  }
}
