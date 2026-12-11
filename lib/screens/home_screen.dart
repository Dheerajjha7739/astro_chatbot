// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/birth_details.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  String? _gender;
  DateTime? _dob;
  TimeOfDay? _tob;
  final _placeController = TextEditingController();
  String? _concern;

  final _dateFormat = DateFormat('dd/MM/yyyy');

  void _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (selected != null) setState(() => _dob = selected);
  }

  void _selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selected != null) setState(() => _tob = selected);
  }

  void _startChat() {
    if (_formKey.currentState!.validate()) {
      final details = BirthDetails(
        fullName: _fullNameController.text,
        gender: _gender!,
        dob: _dob!,
        tob: _tob!,
        place: _placeController.text,
        concern: _concern!,
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ChatScreen(details: details)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,  // Add this to extend the body behind the app bar if needed
      body: Container(
        height: MediaQuery.of(context).size.height,  // Set explicit height to full screen
        width: MediaQuery.of(context).size.width,   // Set explicit width to full screen
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange[300]!, Colors.yellow[100]!],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: Colors.white.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome, size: 40, color: Colors.orange),
                            SizedBox(width: 8),
                            Text(
                              'Enter Your Birth Details',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _fullNameController,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: const Icon(Icons.person, color: Colors.orange),
                            fillColor: Colors.orange[50],
                            filled: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (value) => value!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _gender,
                          decoration: InputDecoration(
                            labelText: 'Gender',
                            prefixIcon: const Icon(Icons.transgender, color: Colors.orange),
                            fillColor: Colors.orange[50],
                            filled: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: ['Male', 'Female', 'Other']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (value) => setState(() => _gender = value),
                          validator: (value) => value == null ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: 'Date of Birth (DD/MM/YYYY)',
                            prefixIcon: const Icon(Icons.calendar_today, color: Colors.orange),
                            fillColor: Colors.orange[50],
                            filled: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onTap: _selectDate,
                          controller: TextEditingController(
                            text: _dob != null ? _dateFormat.format(_dob!) : '',
                          ),
                          validator: (value) => _dob == null ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: 'Time of Birth (HH:MM AM/PM)',
                            prefixIcon: const Icon(Icons.access_time, color: Colors.orange),
                            fillColor: Colors.orange[50],
                            filled: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onTap: _selectTime,
                          controller: TextEditingController(
                            text: _tob != null ? _tob!.format(context) : '',
                          ),
                          validator: (value) => _tob == null ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _placeController,
                          decoration: InputDecoration(
                            labelText: 'Place of Birth (City, State, Country)',
                            prefixIcon: const Icon(Icons.location_on, color: Colors.orange),
                            fillColor: Colors.orange[50],
                            filled: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (value) => value!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _concern,
                          decoration: InputDecoration(
                            labelText: 'Current Concern',
                            prefixIcon: const Icon(Icons.lightbulb, color: Colors.orange),
                            fillColor: Colors.orange[50],
                            filled: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: ['Career', 'Marriage', 'Love', 'Health', 'Finance', 'General']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (value) => setState(() => _concern = value),
                          validator: (value) => value == null ? 'Required' : null,
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton(
                          onPressed: _startChat,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Start Astrology Chat'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}