enum SlotStatus { available, selected, disabled }

class TimeSlotModel {
  final String id;
  final String time;
  final String availabilityLabel;
  final SlotStatus status;

  const TimeSlotModel({
    required this.id,
    required this.time,
    required this.availabilityLabel,
    required this.status,
  });

  TimeSlotModel copyWith({SlotStatus? status}) {
    return TimeSlotModel(
      id: id,
      time: time,
      availabilityLabel: availabilityLabel,
      status: status ?? this.status,
    );
  }

  factory TimeSlotModel.fromJson(Map<String, dynamic> json) {
    return TimeSlotModel(
      id: json['id'] as String,
      time: json['time'] as String,
      availabilityLabel: json['availability_label'] as String,
      status: _statusFromString(json['status'] as String? ?? 'available'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'time': time,
      'availability_label': availabilityLabel,
      'status': status.name,
    };
  }

  static SlotStatus _statusFromString(String value) {
    switch (value) {
      case 'selected':
        return SlotStatus.selected;
      case 'disabled':
        return SlotStatus.disabled;
      default:
        return SlotStatus.available;
    }
  }
}
