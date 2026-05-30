import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/features/auth/data/datasource/auth_local_datasource.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _localDataSource = AuthLocalDataSource();
  final _nameController = TextEditingController(text: 'Johny Moving');
  final _phoneController = TextEditingController(text: '+971 50 123 4567');
  final _emailController = TextEditingController(text: 'johny@networkmovers.com');

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final user = await _localDataSource.getUser();
    if (user != null && mounted) {
      setState(() {
        final fullName = '${user.firstName} ${user.lastName}'.trim();
        _nameController.text = fullName.isNotEmpty ? fullName : user.username;
        _phoneController.text = user.phoneNumber;
        _emailController.text = user.email;
      });
    }
  }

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
        _buildTextField('Full Name', _nameController, Icons.person_outline_rounded),
        const SizedBox(height: 20),
        _buildTextField('Phone Number', _phoneController, Icons.phone_android_rounded),
        const SizedBox(height: 20),
        _buildTextField('Email Address', _emailController, Icons.email_outlined),
        const SizedBox(height: 20),
        _buildTextFieldWithStaticVal('Preferred Language', 'English', Icons.language_rounded),
        const SizedBox(height: 20),
        _buildTextFieldWithStaticVal('Date of Birth', '12 / 05 / 1995', Icons.cake_outlined),
        const SizedBox(height: 20),
        _buildTextFieldWithStaticVal('Company Name (Optional)', 'Network Movers LLC', Icons.business_outlined),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

  Widget _buildTextFieldWithStaticVal(String label, String initialValue, IconData icon) {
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
