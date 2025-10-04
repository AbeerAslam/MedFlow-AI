import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/time_slot.dart';
import '../../models/doctor.dart';
import '../../services/availability_service.dart';
import '../../services/doctor_service.dart';
import '../../widgets/entity_card.dart';

class AvailabilityPage extends StatefulWidget {
  @override
  _AvailabilityPageState createState() => _AvailabilityPageState();
}

class _AvailabilityPageState extends State<AvailabilityPage> {
  final AvailabilityService _slotService = AvailabilityService();
  final DoctorService _doctorService = DoctorService();

  late Future<List<TimeSlot>> _slotsFuture;
  late Future<List<Doctor>> _doctorsFuture;

  String _selectedDoctorId = "";

  final _dateController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();
  Doctor? _selectedDoctor;

  @override
  void initState() {
    super.initState();
    _slotsFuture = _slotService.getAll();
    _doctorsFuture = _doctorService.getAll();
  }

  void _refresh() {
    setState(() {
      _slotsFuture = _slotService.getAll();
    });
  }

  void _addTimeSlotDialog(List<Doctor> doctors) {
    Doctor? tempSelectedDoctor = _selectedDoctor;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              backgroundColor: Color.fromARGB(239, 3, 21, 44),
              title: const Text("Add Time Slot", style: TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    DropdownButton<Doctor>(
                      dropdownColor: Color(0xFF1E293B),
                      isExpanded: true,
                      value: tempSelectedDoctor,
                      hint: const Text("Select Doctor", style: TextStyle(color: Colors.grey)),
                      items: doctors.map((doc) {
                        return DropdownMenuItem(
                          value: doc,
                          child: Text(doc.name, style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (doc) => dialogSetState(() {
                        tempSelectedDoctor = doc;
                      }),
                    ),
                    _textInput("Date", _dateController, onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2023),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) {
                        _dateController.text = DateFormat("yyyy-MM-dd").format(date);
                      }
                    }),
                    _textInput("Start Time", _startTimeController, onTap: () async {
                      final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (time != null) _startTimeController.text = time.format(context);
                    }),
                    _textInput("End Time", _endTimeController, onTap: () async {
                      final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (time != null) _endTimeController.text = time.format(context);
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () async {
                    if (tempSelectedDoctor != null &&
                        _dateController.text.isNotEmpty &&
                        _startTimeController.text.isNotEmpty &&
                        _endTimeController.text.isNotEmpty) {
                      // Assign to the parent state once confirmed
                      setState(() => _selectedDoctor = tempSelectedDoctor);
                      await _slotService.create({
                        "doctorId": tempSelectedDoctor!.id,
                        "doctorName": tempSelectedDoctor!.name,
                        "date": _dateController.text,
                        "startTime": _startTimeController.text,
                        "endTime": _endTimeController.text,
                        "status": "Available",
                      });
                      Navigator.pop(context);
                      _clearInputs();
                      _refresh();
                    }
                  },
                  child: const Text("Add Slot"),
                ),
              ],
            );
          },
        );
      },
    );
  }


  void _clearInputs() {
    _selectedDoctor = null;
    _dateController.clear();
    _startTimeController.clear();
    _endTimeController.clear();
  }

  Widget _textInput(String label, TextEditingController controller, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        readOnly: onTap != null,
        onTap: onTap,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.tealAccent),
          filled: true,
          fillColor: Color(0xFF334155),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Available':
        return Colors.green;
      case 'Booked':
        return Colors.red;
      case 'Blocked':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Map<String, List<TimeSlot>> _groupByDate(List<TimeSlot> slots) {
    final map = <String, List<TimeSlot>>{};
    for (var s in slots) {
      map.putIfAbsent(s.date, () => []).add(s);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<List<Doctor>>(
            future: _doctorsFuture,
            builder: (_, docSnap) {
              if (!docSnap.hasData) return Center(child: CircularProgressIndicator());
              final doctors = docSnap.data!;
              return Column(
                children: [
                  // Header Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Icon(Icons.schedule, color: Colors.tealAccent, size: 28),
                        SizedBox(width: 12),
                        Text(
                          "Slots",
                          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                        ),

                      ],
                    ),
                  ),

                  SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        DropdownButton<String>(
                          dropdownColor: Colors.teal,
                          value: _selectedDoctorId.isEmpty ? null : _selectedDoctorId,
                          hint: Text("Filter by Doctor", style: TextStyle(color: Colors.white)),
                          items: [
                            DropdownMenuItem(value: "", child: Text("All Doctors", style: TextStyle(color: Colors.white))),
                            ...doctors.map((d) => DropdownMenuItem(
                                value: d.id, child: Text(d.name, style: TextStyle(color: Colors.white)))),
                          ],
                          underline: Container(height: 2, color: Colors.teal),
                          onChanged: (val) => setState(() => _selectedDoctorId = val ?? ""),
                        ),
                        SizedBox(width: 20),
                        ElevatedButton.icon(
                          icon: Icon(Icons.add,color: Colors.white,),
                          label: Text("Add Time Slot"),
                          onPressed: () => _addTimeSlotDialog(doctors),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),
                  Expanded(
                    child: FutureBuilder<List<TimeSlot>>(
                      future: _slotsFuture,
                      builder: (_, slotSnap) {
                        if (!slotSnap.hasData) return Center(child: CircularProgressIndicator());

                        final filtered = slotSnap.data!
                            .where((s) => _selectedDoctorId.isEmpty || s.doctorId == _selectedDoctorId)
                            .toList()
                          ..sort((a, b) => DateTime.parse(b.date).compareTo(DateTime.parse(a.date)));

                        final grouped = _groupByDate(filtered);

                        if (grouped.isEmpty) {
                          return Center(child: Text("No availability slots found", style: TextStyle(color: Colors.grey)));
                        }

                        return SingleChildScrollView(
                          padding: EdgeInsets.only(bottom: 20), // Optional padding
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: grouped.entries.map((entry) {
                              final slots = entry.value;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 16),
                                  Text(
                                    DateFormat('EEEE, MMMM d, y').format(DateTime.parse(entry.key)),
                                    style: TextStyle(color: Colors.tealAccent, fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: 8),
                                  ...slots.map((s) => EntityCard(
                                    title: s.doctorName,
                                    subtitle: "${s.startTime} - ${s.endTime}",
                                    info: {
                                      'Date': s.date,
                                    },
                                    tags: [
                                      {
                                        'label': s.status,
                                        'color': _statusColor(s.status),
                                      }
                                    ],
                                    notes: null,
                                  )),
                                ],
                              );
                            }).toList(),
                          ),
                        );

                      },
                    ),
                  ),

                ],
              );
            },
          ),
        ),
    ),
    );
  }
}
