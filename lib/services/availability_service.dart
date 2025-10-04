import '../models/time_slot.dart';
import 'base_api_service.dart';

class AvailabilityService extends BaseApiService<TimeSlot> {
  AvailabilityService()
      : super(
    baseUrl: 'http://10.0.2.2:8005/availabilities',
    fromJson: (json) => TimeSlot.fromJson(json),
  );
}
