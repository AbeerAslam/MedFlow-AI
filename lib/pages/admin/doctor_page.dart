import 'package:flutter/material.dart';
import '../../widgets/app_scaffold.dart';
import '../../models/doctor.dart';
import '../../services/doctor_service.dart';
import '../../widgets/entity_card.dart';
import '../../widgets/search_filter_bar.dart';
import '../../utils/list_filters.dart';

class DoctorsPage extends StatefulWidget {
  @override
  _DoctorsPageState createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  final DoctorService _service = DoctorService();
  final TextEditingController _searchController = TextEditingController();
  String _filterSpecialization = '';
  late Future<List<Doctor>> _doctorsFuture;

  // Controllers for Add Doctor form
  final _nameCtrl = TextEditingController();
  final _specialCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  final _ratingCtrl = TextEditingController(text: '4.0');
  final _descriptionCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _doctorsFuture = _service.getAll();
  }

  void _refresh() {
    setState(() => _doctorsFuture = _service.getAll());
  }

  Color _availabilityColor(String status) {
    switch (status) {
      case 'Available':
        return Colors.green;
      case 'Busy':
        return Colors.yellow;
      case 'Offline':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  void _showAddDoctorDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Color.fromARGB(199, 3, 21, 44),
        title: Text("Add Doctor", style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _field("Name", _nameCtrl),
              _field("Specialization", _specialCtrl),
              _field("Location", _locationCtrl),
              _field("Contact", _contactCtrl),
              _field("Experience (years)", _experienceCtrl, isNumber: true),
              _field("Rating", _ratingCtrl, isNumber: true),
              _field("Description", _descriptionCtrl),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: Text("Cancel", style: TextStyle(color: Colors.grey)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.tealAccent, foregroundColor: Colors.black),
            onPressed: () async {
              await _service.create({
                "name": _nameCtrl.text,
                "specialization": _specialCtrl.text,
                "location": _locationCtrl.text,
                "contact": _contactCtrl.text,
                "experience": int.tryParse(_experienceCtrl.text) ?? 0,
                "rating": double.tryParse(_ratingCtrl.text) ?? 4.0,
                "description": _descriptionCtrl.text,
                "availability": "Available",
              });
              Navigator.pop(context);
              _clearForm();
              _refresh();
            },
            child: Text("Add Doctor"),
          )
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label, labelStyle: TextStyle(color: Colors.tealAccent),
          filled: true, fillColor: Color(0xFF334155),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  void _clearForm() {
    _nameCtrl.clear();
    _specialCtrl.clear();
    _locationCtrl.clear();
    _contactCtrl.clear();
    _experienceCtrl.clear();
    _ratingCtrl.text = '4.0';
    _descriptionCtrl.clear();
  }
  //Color(0xFF0F172A)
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

                  const Icon(Icons.person_pin_outlined, color: Colors.tealAccent, size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    "Doctors",
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _showAddDoctorDialog,
                    icon: const Icon(Icons.person_add,color: Colors.white,),
                    label: const Text("Add Doctor"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  )
                ],
              ),
              const SizedBox(height: 16),
              SearchFilterBar(
                searchHint: "Search doctors by name, specialty, or location...",
                searchController: _searchController,
                selectedFilter: _filterSpecialization.isEmpty ? 'All Specializations' : _filterSpecialization,
                filterOptions: ['All Specializations','General Physician','Neurology','Cardiology','Paediatrics','Pulmunology'],
                onFilterChange: (val) {
                  setState(() => _filterSpecialization = (val == 'All Specializations') ? '' : val);
                },
              ),
              SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<Doctor>>(
                  future: _doctorsFuture,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
                    if (snap.hasError) return Center(child: Text("Error loading doctors", style: TextStyle(color: Colors.red)));

                    final fullList = snap.data ?? [];
                    final filtered = applySearchAndFilter<Doctor>(
                      data: fullList,
                      searchText: _searchController.text,
                      filterValue: _filterSpecialization,
                      searchMatch: (d, text) =>
                      d.name.toLowerCase().contains(text.toLowerCase()) ||
                          d.specialization.toLowerCase().contains(text.toLowerCase()) ||
                          d.location.toLowerCase().contains(text.toLowerCase()),
                      filterMatch: (d, value) => value.isEmpty || d.specialization == value,
                    );

                    if (filtered.isEmpty) {
                      return Center(child: Text("No doctors found", style: TextStyle(color: Colors.grey)));
                    }

                    return  ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final d = filtered[i];
                        return Stack(
                          //crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            EntityCard(
                              title: d.name,
                              subtitle: d.specialization,
                              tags: [{'label': d.availability, 'color': _availabilityColor(d.availability)}],
                              info: {
                                "Location": d.location,
                                "Experience": "${d.experience} yrs",
                                "Rating": d.rating.toString(),
                              },
                              notes: d.description.isNotEmpty ? d.description : null,
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.edit, color: Colors.tealAccent),
                                    onPressed: () {
                                      // handle edit if needed
                                    },
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.redAccent),
                                    onPressed: () async {
                                      await _service.delete(d.id);
                                      _refresh();
                                    },
                                  ),
                                ],
                              ),
                            ),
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
}
