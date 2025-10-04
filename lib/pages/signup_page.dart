import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/authorization/auth_provider.dart';
import '../services/patient_service.dart';
import 'dashboard.dart';
import 'login_page.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/auth_widgets/page_header.dart';
import '../widgets/auth_widgets/form_card.dart';
import '../widgets/auth_widgets/form_input_field.dart';
import '../widgets/auth_widgets/primary_button.dart';
import '../widgets/auth_widgets/auth_footer.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final dobController = TextEditingController();
  final emailPhoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  String? selectedGender;
  bool _isCreatingAccount = false;


  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const PageHeader(
                title: 'Create Your Account',
                subtitle: 'Join MedFlow AI',
              ),
              FormCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Sign Up',
                          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FormInputField(controller: nameController, label: 'Full Name'),
                      const SizedBox(height: 16),
                      _buildDatePickerField(),
                      const SizedBox(height: 16),
                      _buildGenderDropdown(),
                      const SizedBox(height: 16),
                      FormInputField(controller: emailPhoneController, label: 'Email or Phone Number'),
                      const SizedBox(height: 16),
                      FormInputField(controller: passwordController, label: 'Password', obscureText: true),
                      const SizedBox(height: 16),
                      FormInputField(
                        controller: confirmPasswordController,
                        label: 'Confirm Password',
                        obscureText: true,
                        validator: (value) => value != passwordController.text ? 'Passwords do not match' : null,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isCreatingAccount
                            ? null
                            : () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() => _isCreatingAccount = true);
                            final auth = Provider.of<AuthProvider>(context, listen: false);

                            try {
                              await auth.signup({
                                'name': nameController.text.trim(),
                                'date_of_birth': dobController.text.trim(),
                                'gender': selectedGender!.toLowerCase(),
                                'contact': emailPhoneController.text.trim(),
                                'password': passwordController.text.trim(),
                              });

                              if (!auth.isAuthenticated) {
                                throw Exception("Signup failed.");
                              }

                              final service = PatientService();

                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DashboardScreen(
                                    role: auth.user?.role ?? 'unknown',
                                    contact: auth.user?.contact ?? '',
                                    patientService: service,
                                  ),
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e.toString().replaceFirst('Exception: ', ''),style: TextStyle(color: Colors.white),),
                                  backgroundColor: const Color.fromARGB(255, 103, 6, 6),
                                ),
                              );
                            } finally {
                              if (mounted) setState(() => _isCreatingAccount = false);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isCreatingAccount
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : const Text('Create Account'),
                      ),


                      const SizedBox(height: 16),
                      AuthFooter(
                        text: "Already have an account?",
                        linkText: "Sign in here",
                        onPressed: () {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickerField() {
    return GestureDetector(
      onTap: () async {
        final pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime(2000),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: Colors.cyan,
                  surface: Color(0xFF1E293B),
                  onSurface: Colors.white,
                ),
                dialogBackgroundColor: Color(0xFF0F172A),
              ),
              child: child!,
            );
          },
        );

        if (pickedDate != null) {
          setState(() {
            dobController.text = '${pickedDate.month}/${pickedDate.day}/${pickedDate.year}';
          });
        }
      },
      child: AbsorbPointer(
        child: FormInputField(
          controller: dobController,
          label: 'Date of Birth (mm/dd/yyyy)',
          validator: (value) => value!.isEmpty ? 'Please select a date' : null,
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedGender,
      dropdownColor: const Color.fromARGB(255, 25, 25, 35),
      decoration: const InputDecoration(
        labelText: 'Gender',
        labelStyle: TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.cyan),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      style: const TextStyle(color: Colors.white),
      items: ['Male', 'Female', 'Other']
          .map((gender) => DropdownMenuItem(
        value: gender,
        child: Text(gender, style: const TextStyle(color: Colors.white)),
      ))
          .toList(),
      onChanged: (value) => setState(() => selectedGender = value),
      validator: (value) => value == null ? 'Please select a gender' : null,
    );
  }
}
