import '../models/patient_info.dart';
import 'base_api_service.dart';

class PatientService extends BaseApiService<PatientInfo> {
  PatientService()
      : super(
    baseUrl: 'http://10.0.2.2:8005/patients',
    fromJson: (json) => PatientInfo.fromJson(json),
  );

  Future<PatientInfo> createPatient(PatientInfo patient) => create(patient.toJson());
  Future<PatientInfo> updatePatient(String id, PatientInfo patient) => update(id, patient.toJson());
}
