import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:driver_request_user/features/auth/providers/auth_provider.dart';
import 'package:driver_request_user/features/ride_request/providers/ride_request_provider.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _pickupController = TextEditingController();
  final _destinationController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedCar = 'Premium Sedan';

  final List<String> _carTypes = ['Premium Sedan', 'Luxury SUV', 'Electric Elite'];

  @override
  Widget build(BuildContext context) {
    final rideProvider = Provider.of<RideRequestProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Request Drive')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLocationField('PICKUP LOCATION', _pickupController, Icons.circle_outlined, 'Enter pickup address'),
              const SizedBox(height: 32),
              _buildLocationField('DESTINATION', _destinationController, Icons.location_on_rounded, 'Enter destination'),
              const SizedBox(height: 48),
              const Text('SELECT VEHICLE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                children: _carTypes.map((type) => ChoiceChip(
                  label: Text(type),
                  selected: _selectedCar == type,
                  onSelected: (selected) => setState(() => _selectedCar = type),
                  selectedColor: const Color(0xFFD4AF37).withOpacity(0.2),
                  labelStyle: TextStyle(color: _selectedCar == type ? const Color(0xFFD4AF37) : Colors.black, fontWeight: FontWeight.bold),
                )).toList(),
              ),
              const SizedBox(height: 48),
              _buildField('DRIVER NOTES (OPTIONAL)', _notesController, Icons.notes_rounded, 'e.g. Please wait near the gate'),
              const SizedBox(height: 64),
              if (rideProvider.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(rideProvider.error!, style: const TextStyle(color: Colors.red)),
                ),
              ElevatedButton(
                onPressed: rideProvider.isLoading
                    ? null
                    : () async {
                        if (_pickupController.text.isNotEmpty && _destinationController.text.isNotEmpty) {
                          final success = await rideProvider.createRequest(
                            phoneNumber: authProvider.phoneNumber!,
                            pickup: _pickupController.text,
                            destination: _destinationController.text,
                            carType: _selectedCar,
                            notes: _notesController.text,
                          );
                          if (success && mounted) Navigator.pop(context);
                        }
                      },
                child: rideProvider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Confirm Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationField(String label, TextEditingController controller, IconData icon, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          decoration: InputDecoration(prefixIcon: Icon(icon, size: 20), hintText: hint),
        ),
      ],
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          decoration: InputDecoration(prefixIcon: Icon(icon, size: 20), hintText: hint),
        ),
      ],
    );
  }
}
