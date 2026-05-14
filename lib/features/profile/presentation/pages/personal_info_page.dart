import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';

class PersonalInfoPage extends StatelessWidget {
  const PersonalInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Personal Information')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildPhotoSection(),
            const SizedBox(height: 32),
            _buildInfoForm(),
            const SizedBox(height: 40),
            AppButton(text: 'Save Changes', onPressed: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Center(
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppTheme.primaryColor, width: 2)),
            child: const CircleAvatar(
              radius: 60,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=johny'),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: AppTheme.primaryColor, shape: BoxShape.circle),
              child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoForm() {
    return Column(
      children: [
        _buildTextField('Full Name', 'Johny Moving', Icons.person_outline_rounded),
        const SizedBox(height: 20),
        _buildTextField('Phone Number', '+971 50 123 4567', Icons.phone_android_rounded),
        const SizedBox(height: 20),
        _buildTextField('Email Address', 'johny@networkmovers.com', Icons.email_outlined),
        const SizedBox(height: 20),
        _buildTextField('Preferred Language', 'English', Icons.language_rounded),
        const SizedBox(height: 20),
        _buildTextField('Date of Birth', '12 / 05 / 1995', Icons.cake_outlined),
        const SizedBox(height: 20),
        _buildTextField('Company Name (Optional)', 'Network Movers LLC', Icons.business_outlined),
      ],
    );
  }

  Widget _buildTextField(String label, String initialValue, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: TextField(
        controller: TextEditingController(text: initialValue),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }
}
