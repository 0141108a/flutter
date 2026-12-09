import 'package:flutter/foundation.dart';

import 'trip_status.dart';

@immutable
class Trip {
  const Trip({
    required this.countryCode,
    required this.countryName,
    required this.startDate,
    required this.endDate,
    required this.budget,
    this.id,
    this.notes,
    this.rating,
  });

  final String? id;
  final String countryCode;
  final String countryName;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String? notes;
  final int? rating;

  int get nights => endDate.difference(startDate).inDays;

  TripStatus statusAt(DateTime now) {
    if (now.isBefore(startDate)) {
      return TripStatus.planned;
    }
    if (now.isAfter(endDate)) {
      return TripStatus.past;
    }
    return TripStatus.ongoing;
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    final countryCode = json['countryCode'];
    final countryName = json['countryName'];
    final budget = json['budget'];
    if (countryCode is! String) {
      throw const FormatException('Trip.countryCode: expected String');
    }
    if (countryName is! String) {
      throw const FormatException('Trip.countryName: expected String');
    }
    if (budget is! num) {
      throw const FormatException('Trip.budget: expected number');
    }

    final rawId = json['id'];
    final String? id = switch (rawId) {
      final String s => s,
      final num n => n.toString(),
      _ => null,
    };

    final rawNotes = json['notes'];
    if (rawNotes != null && rawNotes is! String) {
      throw const FormatException('Trip.notes: expected String or null');
    }

    final rawRating = json['rating'];
    if (rawRating != null && rawRating is! num) {
      throw const FormatException('Trip.rating: expected number or null');
    }

    return Trip(
      id: id,
      countryCode: countryCode,
      countryName: countryName,
      startDate: _date(json['startDate'], 'startDate'),
      endDate: _date(json['endDate'], 'endDate'),
      budget: budget.toDouble(),
      notes: rawNotes is String ? rawNotes : null,
      rating: rawRating is num ? rawRating.toInt() : null,
    );
  }

  static DateTime _date(Object? raw, String field) {
    final parsed = raw is String ? DateTime.tryParse(raw) : null;
    if (parsed == null) {
      throw FormatException('Trip.$field: expected an ISO date string');
    }
    return parsed;
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'countryCode': countryCode,
    'countryName': countryName,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'notes': notes,
    'rating': rating,
  };

  Trip copyWith({
    String? id,
    String? countryCode,
    String? countryName,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
  }) => Trip(
    id: id ?? this.id,
    countryCode: countryCode ?? this.countryCode,
    countryName: countryName ?? this.countryName,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    notes: notes ?? this.notes,
    rating: rating ?? this.rating,
  );
}
