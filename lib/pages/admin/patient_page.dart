
import 'package:flutter/material.dart';
import 'package:medflow_ai/widgets/search_filter_bar.dart';
import '../../models/patient_info.dart';
import '../../services/patient_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/entity_card.dart';

class PatientsPage extends StatefulWidget {
  final PatientService service;

  const PatientsPage({super.key, required this.service});

  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  late Future<List<PatientInfo>> _patientsFuture;
  final TextEditingController _searchController = TextEditingController();

  String _statusFilter = 'All';


  @override
  void initState() {
    super.initState();
    _patientsFuture = widget.service.getAll();
    _searchController.addListener(() => setState(() {})); // 🔄 Update list on typing

  }

  void _refresh() {
    setState(() {
      _patientsFuture = widget.service.getAll();
    });
  }

  Future<void> _addPatient(PatientInfo patient) async {
    await widget.service.createPatient(patient);
    _refresh();
  }

  Future<void> _deletePatient(String id) async {
    await widget.service.delete(id);
    _refresh();
  }

  void _showAddPatientDialog() {
    showDialog(
      context: context,
      builder: (_) => _AddPatientDialog(onSave: _addPatient),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [

                  const Icon(Icons.personal_injury_outlined, color: Colors.tealAccent, size: 28),
                   const SizedBox(width: 12),
                  const Text(
                    "Patients",
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _showAddPatientDialog,
                    icon: const Icon(Icons.person_add,color: Colors.white,),
                    label: const Text("Add Patient"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  )
                ],
              ),
              const SizedBox(height: 16),
              SearchFilterBar(
                  searchHint: "Search patients...",
                  searchController: _searchController,
                  selectedFilter: _statusFilter,
                  filterOptions: ['All', 'Male', 'Female', 'Other'],
                  onFilterChange: (val) => setState(() => _statusFilter = val),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<PatientInfo>>(
                  future: _patientsFuture,
                  builder: (_, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red)));
                    }

                    final patients = (snapshot.data ?? []).where((p) {
                      final query = _searchController.text.toLowerCase();
                      final matchesSearch = p.name.toLowerCase().contains(query) || p.symptoms.toLowerCase().contains(query);
                      final matchesFilter = _statusFilter == 'All' || p.gender.toLowerCase() == _statusFilter.toLowerCase();
                      return matchesSearch && matchesFilter;
                    }).toList();


                    if (patients.isEmpty) {
                      return const Center(child: Text("No patients found", style: TextStyle(color: Colors.white54)));
                    }

                    return ListView.builder(
                      itemCount: patients.length,
                      itemBuilder: (_, i) {
                        final p = patients[i];
                        return Stack(
                          children: [
                            EntityCard(
                              title: p.name,
                              subtitle: '${p.age} • ${p.gender}',
                              info: {
                                'Contact': p.contact,
                                'Location': p.location,
                                'Symptoms': p.symptoms,
                                'Medical History': p.medicalHistory
                              },
                              actions: [],
                            ),
                            Positioned(
                              right: 16,
                              top: 16,
                              child: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.redAccent),
                                onPressed: () => _deletePatient(p.id),
                              ),
                            )
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),

        ),
      ),
    );
  }

  void _showDetails(PatientInfo p) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(p.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Contact: ${p.contact}'),
            Text('Age: ${p.age}'),
            Text('Gender: ${p.gender}'),
            Text('Symptoms: ${p.symptoms}'),
            Text('Location: ${p.location}'),
            Text('Medical History: ${p.medicalHistory}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}
class _AddPatientDialog extends StatefulWidget {
  final Future<void> Function(PatientInfo) onSave;
  const _AddPatientDialog({required this.onSave});

  @override
  State<_AddPatientDialog> createState() => _AddPatientDialogState();
}

class _AddPatientDialogState extends State<_AddPatientDialog> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _data = {
    'name': '',
    'dob': '',
    'gender': '',
    'contact': '',
    'symptoms': '',
    'location': null,
    'medicalHistory': ''
  };

  final List<String> _locations = [
    'Lahore', 'Karachi', 'Islamabad', 'Peshawar', 'Quetta'
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color.fromARGB(199, 3, 21, 44),
      title: const Text('Add New Patient', style: TextStyle(color: Colors.white)),
      content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name
                TextFormField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Name',
                    labelStyle: const TextStyle(color: Colors.tealAccent),
                    filled: true,
                    fillColor: const Color(0xFF334155),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onSaved: (v) => _data['name'] = v?.trim() ?? '',
                  validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
                const SizedBox(height: 8),

                // Gender Dropdown
                DropdownButtonFormField<String>(
                  value: ['male', 'female', 'other'].contains(_data['gender']) ? _data['gender'] : null,
                  decoration: InputDecoration(
                    labelText: 'Gender',
                    labelStyle: const TextStyle(color: Colors.tealAccent),
                    filled: true,
                    fillColor: const Color(0xFF334155),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  dropdownColor: const Color(0xFF334155),
                  items: ['male', 'female', 'other'].map((gender) {
                    return DropdownMenuItem(
                      value: gender,
                      child: Text(
                        gender[0].toUpperCase() + gender.substring(1),
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => _data['gender'] = val,
                  validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 8),

                // DOB Picker
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime(2000),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() {
                        _data['dob'] = picked.toIso8601String();
                      });
                    }
                  },
                  child: AbsorbPointer(
                    child: TextFormField(
                      controller: TextEditingController(text: _data['dob']?.split('T')[0] ?? ''),
                      decoration: InputDecoration(
                        labelText: 'Date of Birth',
                        labelStyle: const TextStyle(color: Colors.tealAccent),
                        filled: true,
                        fillColor: const Color(0xFF334155),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      validator: (v) => (_data['dob']?.isEmpty ?? true) ? 'Required' : null,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Contact
                TextFormField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Contact',
                    labelStyle: const TextStyle(color: Colors.tealAccent),
                    filled: true,
                    fillColor: const Color(0xFF334155),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onSaved: (v) => _data['contact'] = v?.trim() ?? '',
                  validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
                const SizedBox(height: 8),

                // Location Dropdown
                DropdownButtonFormField<String>(
                  value: _locations.contains(_data['location']) ? _data['location'] : null,
                  decoration: InputDecoration(
                    labelText: 'Location',
                    labelStyle: const TextStyle(color: Colors.tealAccent),
                    filled: true,
                    fillColor: const Color(0xFF334155),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  dropdownColor: const Color(0xFF334155),
                  items: _locations.map((loc) {
                    return DropdownMenuItem(
                      value: loc,
                      child: Text(loc, style: const TextStyle(color: Colors.white)),
                    );
                  }).toList(),
                  onChanged: (val) => _data['location'] = val,
                  validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 8),

                // Symptoms
                TextFormField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Symptoms',
                    labelStyle: const TextStyle(color: Colors.tealAccent),
                    filled: true,
                    fillColor: const Color(0xFF334155),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onSaved: (v) => _data['symptoms'] = v?.trim() ?? '',
                  validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
                const SizedBox(height: 8),

                // Medical History
                TextFormField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Medical History',
                    labelStyle: const TextStyle(color: Colors.tealAccent),
                    filled: true,
                    fillColor: const Color(0xFF334155),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onSaved: (v) => _data['medicalHistory'] = v?.trim() ?? '',
                  validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
              ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent, foregroundColor: Colors.black),
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              _formKey.currentState!.save();
              final patient = PatientInfo.fromJson(_data);
              Navigator.pop(context);
              widget.onSave(patient);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }

}
