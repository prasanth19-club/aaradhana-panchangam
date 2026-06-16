import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class PanchangamApiService {
  PanchangamApiService({this.baseUrl = 'http://10.0.2.2:3000'});

  final String baseUrl;
  final Duration _timeout = const Duration(seconds: 5);

  Future<Panchangam> fetchPanchangam() async {
    final uri = Uri.parse('$baseUrl/api/panchangam');

    try {
      final response =
          await http.get(uri, headers: _defaultHeaders).timeout(_timeout);

      if (response.statusCode != 200) {
        throw HttpException('Failed to load panchangam',
            statusCode: response.statusCode);
      }

      final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
      return Panchangam.fromJson(jsonMap);
    } on TimeoutException {
      throw HttpException('Request timed out', statusCode: 0);
    } on SocketException {
      throw HttpException('Network error', statusCode: 0);
    } on FormatException {
      throw HttpException('Invalid response format', statusCode: 0);
    }
  }

  Future<List<Slot>> fetchSlots({required String date}) async {
    final uri = Uri.parse('$baseUrl/api/slots').replace(
      queryParameters: <String, String>{'date': date},
    );

    try {
      final response =
          await http.get(uri, headers: _defaultHeaders).timeout(_timeout);

      if (response.statusCode != 200) {
        throw HttpException('Failed to load slots for date $date',
            statusCode: response.statusCode);
      }

      // Decode the response body and support either:
      // 1. A root JSON array: [ { ... }, { ... } ]
      // 2. A wrapper object: { "slots": [ ... ] } or { "data": [ ... ] }
      final decoded = jsonDecode(response.body);

      List<dynamic>? srcList;

      if (decoded == null) {
        srcList = <dynamic>[];
      } else if (decoded is List) {
        srcList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        if (decoded['slots'] is List) {
          srcList = decoded['slots'] as List<dynamic>;
        } else if (decoded['data'] is List) {
          srcList = decoded['data'] as List<dynamic>;
        } else {
          // Unexpected shape - try to be defensive and return empty list
          srcList = <dynamic>[];
        }
      } else {
        // Unexpected decoded type - return empty
        srcList = <dynamic>[];
      }

      return srcList
          .map((dynamic item) => Slot.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw HttpException('Request timed out', statusCode: 0);
    } on SocketException {
      throw HttpException('Network error', statusCode: 0);
    } on FormatException {
      throw HttpException('Invalid response format', statusCode: 0);
    }
  }

  Map<String, String> get _defaultHeaders => <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
}

class Panchangam {
  Panchangam({required this.month, required this.specialDays});

  final String month;
  final List<SpecialDay> specialDays;

  factory Panchangam.fromJson(Map<String, dynamic> json) {
    final rawDays = json['specialDays'] as List<dynamic>? ?? <dynamic>[];

    return Panchangam(
      month: json['month'] as String,
      specialDays: rawDays
          .map((dynamic item) =>
              SpecialDay.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SpecialDay {
  SpecialDay({required this.date, required this.type});

  final String date;
  final String type;

  factory SpecialDay.fromJson(Map<String, dynamic> json) {
    return SpecialDay(
      date: json['date'] as String,
      type: json['type'] as String,
    );
  }
}

class Slot {
  Slot({
    required this.id,
    required this.time,
    required this.availableSeats,
    required this.status,
  });

  final int id;
  final String time;
  final int availableSeats;
  final String status;

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      id: json['id'] as int,
      time: json['time'] as String,
      availableSeats: json['availableSeats'] as int,
      status: json['status'] as String,
    );
  }
}

class HttpException implements Exception {
  HttpException(this.message, {required this.statusCode});

  final String message;
  final int statusCode;

  @override
  String toString() => 'HttpException($statusCode): $message';
}
