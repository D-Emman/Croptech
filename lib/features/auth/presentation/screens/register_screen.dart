import 'package:flutter/material.dart';
import 'package:cropsec/core/services/auth_service.dart';
import 'package:cropsec/core/widgets/custom_text_field.dart';
import 'package:cropsec/core/utils/validators.dart';

import '../../../../app/routes.dart';
import '../../../../core/services/auth_service.dart';



class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _isBusiness = false;
  String? _businessType;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await _authService.register(
        fullName: _fullNameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
        isBusiness: _isBusiness,
        businessType: _businessType, name: '', type: '', city: '', state: '', country: '',
      );

      if (result==true) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          _isBusiness ? AppRoutes.businessDashboard : AppRoutes.profile,
              (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registration failed: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              CustomTextField(
                controller: _fullNameController,
                label: 'Full Name',
                prefixIcon: Icons.person,
                validator: Validators.validateName, obscureText: false, keyboardType: null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                label: 'Email Address',
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.validateEmail, obscureText: false,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                label: 'Phone Number',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: Validators.validatePhone, obscureText: false,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _passwordController,
                label: 'Password',
                prefixIcon: Icons.lock,
                obscureText: true,
                validator: Validators.validatePassword,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _confirmPasswordController,
                label: 'Confirm Password',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                validator: (value) => Validators.validateConfirmPassword(
                  value,
                  _passwordController.text,
                ),
              ),
              const SizedBox(height: 20),

              // Business Account Toggle
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.business, color: Colors.blue),
                          const SizedBox(width: 10),
                          const Text(
                            'Business Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Switch(
                            value: _isBusiness,
                            onChanged: (value) {
                              setState(() => _isBusiness = value);
                            },
                          ),
                        ],
                      ),

                      if (_isBusiness) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Business Type',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _businessType,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Select business type',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'farmer',
                              child: Text('Farmer/Producer'),
                            ),
                            DropdownMenuItem(
                              value: 'buyer',
                              child: Text('Buyer/Distributor'),
                            ),
                            DropdownMenuItem(
                              value: 'retailer',
                              child: Text('Retailer'),
                            ),
                            DropdownMenuItem(
                              value: 'exporter',
                              child: Text('Exporter'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() => _businessType = value);
                          },
                          validator: (value) {
                            if (_isBusiness && (value == null || value.isEmpty)) {
                              return 'Please select business type';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Create Account'),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account?'),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.login);
                    },
                    child: const Text('Sign In'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );


  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}

class Validators {
  static var validateName;

  static var validateEmail;

  static var validatePhone;

  static var validatePassword;

  static Type validateConfirmPassword(value, String text) {
    return Widget;
  }
}

CustomTextField({required TextEditingController controller, required String label, required IconData prefixIcon, required validator, required bool obscureText,  TextInputType? keyboardType}) {
}

