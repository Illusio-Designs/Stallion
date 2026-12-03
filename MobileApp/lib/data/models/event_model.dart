import 'package:json_annotation/json_annotation.dart';

part 'event_model.g.dart';

@JsonEnum()
enum EventStatus {
  @JsonValue('upcoming')
  upcoming(value: 'upcoming'),
  @JsonValue('ongoing')
  ongoing(value: 'ongoing'),
  @JsonValue('past')
  past(value: 'past');

  const EventStatus({required this.value});
  final String value;
}

@JsonSerializable()
class EventModel {
  @JsonKey(name: 'event_id')
  final String eventId;
  @JsonKey(name: 'event_name')
  final String eventName;
  @JsonKey(name: 'start_date')
  final DateTime startDate;
  @JsonKey(name: 'end_date')
  final DateTime endDate;
  @JsonKey(name: 'event_location')
  final String? eventLocation;
  @JsonKey(name: 'event_status')
  final EventStatus eventStatus;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  EventModel({
    required this.eventId,
    required this.eventName,
    required this.startDate,
    required this.endDate,
    this.eventLocation,
    required this.eventStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) =>
      _$EventModelFromJson(json);
  Map<String, dynamic> toJson() => _$EventModelToJson(this);
}
