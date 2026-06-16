class BookingModel {
  final String templeName;
  final DateTime selectedDate;
  final String selectedTime;
  final int numberOfDevotees;

  const BookingModel({
    required this.templeName,
    required this.selectedDate,
    required this.selectedTime,
    required this.numberOfDevotees,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      templeName: json['temple_name'] as String,
      selectedDate: DateTime.parse(json['selected_date'] as String),
      selectedTime: json['selected_time'] as String,
      numberOfDevotees: json['number_of_devotees'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temple_name': templeName,
      'selected_date': selectedDate.toIso8601String(),
      'selected_time': selectedTime,
      'number_of_devotees': numberOfDevotees,
    };
  }
}
