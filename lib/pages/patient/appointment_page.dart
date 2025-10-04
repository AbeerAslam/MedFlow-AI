import 'package:flutter/material.dart';
import '../../pages/patient/rag_chatbot_interface.dart';
import '../../models/appointment.dart';
import '../../services/appointment_service.dart';
import '../../widgets/entity_card.dart';
import '../../widgets/search_filter_bar.dart';
import '../../utils/list_filters.dart';
import 'package:file_picker/file_picker.dart';

class AppointmentPage extends StatefulWidget {
  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  final AppointmentService _service = AppointmentService();
  final TextEditingController _searchController = TextEditingController();
  String _statusFilter = 'All';

  late Future<List<Appointment>> _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    _appointmentsFuture = _service.getMyAppointments();
  }

  @override
  Widget build(BuildContext context) {
    return  SafeArea(child:Padding(
          padding: const EdgeInsets.all(16),
          child: Flexible(child:Column(
            children: [
              Row(mainAxisAlignment:MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today, color: Colors.tealAccent, size: 28),
                  SizedBox(width: 12),
                  Text("Appointments",
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),overflow: TextOverflow.ellipsis,),
                ],
              ),
              SizedBox(height: 16),

              SearchFilterBar(
                searchHint: "Search appointments...",
                searchController: _searchController,
                selectedFilter: _statusFilter,
                filterOptions: ['All', 'Confirmed', 'Completed', 'Pending', 'Cancelled'],
                onFilterChange: (val) => setState(() => _statusFilter = val),
              ),

              SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<Appointment>>(
                  future: _appointmentsFuture,
                  builder: (_, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text("Error loading appointments", style: TextStyle(color: Colors.red)));
                    }

                    final appointments = applySearchAndFilter<Appointment>(
                      data: snapshot.data ?? [],
                      searchText: _searchController.text,
                      filterValue: _statusFilter,
                      searchMatch: (item, text) =>
                          item.patientName.toLowerCase().contains(text.toLowerCase()),
                      filterMatch: (item, value) => item.status == value,
                    );

                    if (appointments.isEmpty) {
                      return Center(child: Text("No appointments found", style: TextStyle(color: Colors.grey)));
                    }

                    return ListView.builder(
                      itemCount: appointments.length,
                      itemBuilder: (_, i) {
                        final appt = appointments[i];
                        return
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            EntityCard(
                            title: appt.doctorName,
                            subtitle: appt.date,
                            tags: [
                              {'label': appt.status, 'color': _statusColor(appt.status)},
                              {'label': appt.type, 'color': const Color(0xFF1F9E8F)},
                            ],
                            info: {
                              //"Date": appt.date,
                              "Time": appt.time,
                            },
                            notes: appt.notes,
                          ),
                              if (appt.status == 'Completed') _completedActions(appt.id),
                            ],
                          );
                      },
                    );
                  },
                ),
              )
            ],
          ),),
        ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Confirmed':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Cancelled':
        return Colors.red;
      case 'Completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
  Widget _completedActions(String appointmentId) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _actionButton(
            icon: Icons.upload,
            color: Colors.teal,
            onPressed: () async {
              final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['mp3', 'wav', 'm4a', 'aac'],
              );

              if (result != null && result.files.single.path != null) {
                final filePath = result.files.single.path!;
                try {
                  await _service.uploadAudio(appointmentId, filePath);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("✅ Audio uploaded successfully!")),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("❌ Upload failed")),
                  );
                }
              }
            },
          ),
          SizedBox(width: 12),
          _actionButton(
            icon: Icons.mic,
            color: Colors.red,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RagChatbotInterface(appointmentId: appointmentId),
                ),
              );
            },
          ),
          SizedBox(width: 12),
          _actionButton(
            icon: Icons.chat_bubble_outline_outlined,
            color: Color(0xFF7818C5), // vivid purple
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RagChatbotInterface(appointmentId: appointmentId),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        padding: EdgeInsets.all(16),
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      child: Icon(icon, color: Colors.white),
    );
  }

}
