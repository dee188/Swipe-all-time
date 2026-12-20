import 'package:swipe/modules/events/data/model/event_model_res.dart';

Map<String, dynamic> eventData = {
  "\$id": "67bd5fe400145cb91d0b",
  "user_id": "67b51b59002d2ec077b3",
  "event_name": "Testing Event creation",
  "event_description": "Just use here and there",
  "event_category": "category",
  "event_location": {
    "geo_location": [-37.6558891, 144.9490527],
    "address": "45 National Boulevard, Campbellfield VIC, Australia",
    "city": "Victoria",
    "country": "Australia",
    "postal_code": "3061"
  },
  "event_date": "2025-03-28",
  "event_time": "21:35",
  "event_duration": 4,
  "event_max_participant": 3,
  "event_type": "Free",
  "event_required_items": "White shirt",
  "event_image": "67bd5f256e2349c399f9",
  "\$createdAt": "2025-02-25T06:15:00.364+00:00",
  "\$updatedAt": "2025-02-25T06:15:00.364+00:00"
};

List<EventInfo> eventLoader = List.generate(10, (index) {
  return EventInfo.fromJson(eventData);
}).toList();
