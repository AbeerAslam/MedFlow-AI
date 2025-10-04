import 'package:flutter/material.dart';

import '../../models/dsahboard_stats.dart';
import '../../services/dashboard_service.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  late Future<DashboardStats> _statsFuture;
  final ScrollController _scrollController = ScrollController();


  @override
  void initState() {
    super.initState();
    _statsFuture = DashboardService().fetchStats();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        1500, // or any offset value you want to scroll to
        duration: const Duration(seconds:4),
        curve: Curves.fastEaseInToSlowEaseOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1C),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionCard(

                children: const [
                  SizedBox(height: 12),
                  Center(
                    child: Text(
                      "Book Appointments Instantly with Our AI Medical Assistant",
                      style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      "Experience the future of healthcare with our AI-powered platform that connects you with the right doctors, manages your appointments, and provides instant medical guidance.",
                      style: TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _buildSectionCard(
                children: [
                  const Center(
                    child: Text("Revolutionizing Healthcare Management", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFeatureCard(Icons.chat_bubble_outline_outlined, "AI Medical Assisstant", "Get instant medical recommendations and doctor suggestions based on your symptoms"),
                        const SizedBox(width: 16),
                        _buildFeatureCard(Icons.calendar_today, "Smart Appointment Booking", "Book appointments with doctors based on AI recommendations and availability"),
                        const SizedBox(width: 16),
                        _buildFeatureCard(Icons.mic, "Voice-Powered Consultations", "Describe symptoms through voice notes and get AI-powered medical guidance"),
                        const SizedBox(width: 16),
                        _buildFeatureCard(Icons.person_pin_outlined, "Expert Doctor Network", "Connect with specialized doctors matched to your specific medical needs"),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _buildSectionCard(
                children: [
                  const Center(
                    child: Text("Trusted by Thousands", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  FutureBuilder<DashboardStats>(
                    future: _statsFuture,
                    builder: (_, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError || !snapshot.hasData) {
                        return const Text("Error loading stats", style: TextStyle(color: Colors.red));
                      }

                      final stats = snapshot.data!;
                      return Center(child:Wrap(
                        spacing: 24,
                        runSpacing: 16,
                        children: [
                          _buildStatCard("Medical Specialists","150+" ),
                          _buildStatCard("Successful Consultations", "10,000+"),
                          _buildStatCard("AI Accuracy Rate", "95%"),
                        ],),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

    );
  }
  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color.fromARGB(199, 3, 21, 44),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _buildFeatureCard(IconData icon, String title, String desc) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF101A2B),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(backgroundColor: Colors.teal, child: Icon(icon, color: Colors.white)),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center, // ✅ Center the title text
          ),
          const SizedBox(height: 6),
          Text(
            desc,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
            textAlign: TextAlign.center, // ✅ Center the description text
          ),
        ],
      ),
    );
  }


  Widget _buildStatCard(String label, String count) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1A2E),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
           Text(
                count,
                style: const TextStyle(
                  color: Colors.tealAccent,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

}
