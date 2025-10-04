import 'package:flutter/material.dart';
import 'package:medflow_ai/pages/dashboard.dart';
import 'package:provider/provider.dart';
import '../services/authorization/auth_provider.dart';
import '../services/patient_service.dart';
import 'signup_page.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/auth_widgets//page_header.dart';
import '../widgets/auth_widgets/form_card.dart';
import '../widgets/auth_widgets/form_input_field.dart';
import '../widgets/auth_widgets/primary_button.dart';
import '../widgets/auth_widgets/auth_footer.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailPhoneController = TextEditingController();
  final passwordController = TextEditingController();
  String role = 'Patient';
  bool _isLoading = false;


  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const PageHeader(
                title: 'Welcome to MedFlow AI',
                subtitle: 'Please sign in to your account',
              ),
              FormCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Sign In',
                        style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 25, 25, 35),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ToggleButtons(
                        isSelected: [role == 'Patient', role == 'Admin'],
                        onPressed: (index) {
                          setState(() => role = index == 0 ? 'Patient' : 'Admin');
                        },
                        borderRadius: BorderRadius.circular(8),
                        selectedColor: Colors.white,
                        fillColor: const Color.fromARGB(255, 2, 11, 25),
                        color: Colors.white70,
                        borderColor: Colors.white24,
                        selectedBorderColor: Colors.cyan,
                        hoverColor: Colors.grey,
                        children: const [
                          Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('Patient')),
                          Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('Admin')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    FormInputField(controller: emailPhoneController, label: 'Email or Phone Number'),
                    const SizedBox(height: 16),
                    FormInputField(controller: passwordController, label: 'Password', obscureText: true),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () async {
                        setState(() => _isLoading = true);

                        final auth = Provider.of<AuthProvider>(context, listen: false);
                        try {
                          await auth.login(
                            emailPhoneController.text,
                            passwordController.text,
                            role.toLowerCase(),
                          );

                          if (!auth.isAuthenticated) {
                            throw Exception("Authentication failed.");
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
                          if (mounted) setState(() => _isLoading = false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                          : Text('Sign in as $role'),
                    ),

                    const SizedBox(height: 16),
                    if (role == 'Patient')
                      AuthFooter(
                        text: "Don't have an account?",
                        linkText: "Sign up here",
                        onPressed: () {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignUpPage()));
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ), role: role,
      contact: emailPhoneController.text,
    );
  }
}
