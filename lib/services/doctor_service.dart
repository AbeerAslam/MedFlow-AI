import '../models/doctor.dart';
import 'base_api_service.dart';

class DoctorService extends BaseApiService<Doctor> {
  DoctorService()
      : super(
    baseUrl: 'http://10.0.2.2:8005/doctors',
    fromJson: (json) => Doctor.fromJson(json),
  );
}
