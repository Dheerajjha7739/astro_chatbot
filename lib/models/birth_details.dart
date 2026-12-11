// lib/models/birth_details.dart
import 'package:flutter/material.dart';

class BirthDetails {
  final String fullName;
  final String gender;
  final DateTime dob;
  final TimeOfDay tob;
  final String place;
  final String concern;

  BirthDetails({
    required this.fullName,
    required this.gender,
    required this.dob,
    required this.tob,
    required this.place,
    required this.concern,
  });
}