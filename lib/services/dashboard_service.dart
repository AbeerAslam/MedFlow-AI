import '../models/dsahboard_stats.dart';

class DashboardService {
  Future<DashboardStats> fetchStats() async {
    // Replace with your API call
    await Future.delayed(const Duration(seconds: 1)); // simulate delay
    return DashboardStats(
      totalPatients: 25,
      activeDoctors: 12,
      totalAppointments: 43,
      pendingAppointments: 7,
    );
  }
}
