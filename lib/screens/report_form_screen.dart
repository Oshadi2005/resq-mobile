// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart'; // Needed for timestamp formatting

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _incidentType;
  int? _severity;
  int? _numberOfPeople;
  Position? _currentPosition;
  String? _timestamp;

  bool _needsFood = false;
  bool _needsWater = false;
  bool _needsMedicine = false;
  bool _needsSanitaryNapkins = false;

  final List<String> _incidentTypes = [
    "Landslide",
    "Flood",
    "Road Block",
    "Power Line Down"
  ];

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
    _getCurrentLocation();
    _timestamp = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
  }

  Future<void> _initializeFirebase() async {
    // Check if Firebase is already initialized to avoid error
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location services are disabled.')),
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied.')),
        );
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission denied forever.')),
      );
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    if (!mounted) return;
    setState(() {
      _currentPosition = position;
    });
  }

  Future<void> _saveLocally(Map<String, dynamic> reportData) async {
    final prefs = await SharedPreferences.getInstance();
    // Use a unique ID for local storage if one isn't provided by Firestore (since this is backup)
    final localReport = {
      ...reportData,
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
    };

    final reports = prefs.getStringList('reports') ?? [];
    reports.add(jsonEncode(localReport));
    await prefs.setStringList('reports', reports);
  }

  Future<void> _submitReport() async {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();

      final supplyNeeds = {
        'Food': _needsFood,
        'Water': _needsWater,
        'Medicine': _needsMedicine,
        'Sanitary Napkins': _needsSanitaryNapkins,
      };

      final reportData = {
        'incidentType': _incidentType,
        'numberOfPeople': _numberOfPeople,
        'severity': _severity,
        'supplyNeeds': supplyNeeds,
        'createdAt': FieldValue.serverTimestamp(), // Firestore timestamp
        'location': _currentPosition != null
            ? {
                'lat': _currentPosition!.latitude,
                'lng': _currentPosition!.longitude,
              }
            : null,
        'status': "In Process",
      };

      try {
        // Attempt to save to Firestore
        await FirebaseFirestore.instance.collection('incidents').add(reportData);

        // Success message for cloud submission
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report submitted successfully to cloud!')),
        );

      } catch (e) {
        // If Firestore fails (e.g., offline or permission error), save locally
        final localBackup = {
          ...reportData,
          'createdAt': DateTime.now().toIso8601String(), // Use local timestamp string
        };
        await _saveLocally(localBackup);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Offline: Report saved locally. Will sync later.')),
        );
      }

      // Reset form fields visually after submission attempt
      if (!mounted) return;
      _formKey.currentState?.reset();
      setState(() {
        _incidentType = null;
        _severity = null;
        _numberOfPeople = null;
        _needsFood = false;
        _needsWater = false;
        _needsMedicine = false;
        _needsSanitaryNapkins = false;
      });
      Navigator.pop(context); // Go back to the home screen
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w600),
      filled: true,
      fillColor: Colors.grey.shade100, // Light background for the field
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.orange, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildSeveritySelector() {
    // 1 = Critical (Red) -> 5 = Low (Blue)
    final colors = [Colors.red, Colors.orange, Colors.amber, Colors.lightGreen, Colors.blue];
    final labels = ['Critical', 'High', 'Moderate', 'Low-Medium', 'Low'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(5, (index) {
          final level = index + 1;
          return GestureDetector(
            onTap: () => setState(() => _severity = level),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 24,
                  // Use the corresponding color, but make it lighter if not selected
                  backgroundColor: _severity == level ? colors[index] : colors[index].withOpacity(0.3), 
                  child: Text(
                    '$level',
                    style: TextStyle(
                      color: _severity == level ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(labels[index], style: const TextStyle(fontSize: 10, color: Colors.black54)),
              ],
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // White background
      appBar: AppBar(
        title: const Text('New Incident Report', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange.shade700, // Orange App Bar
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Creative Section
                const Text(
                  'Report Details',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Capture essential information for rapid response. Your location is being tracked automatically.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 24),

                // 1. Incident Type
                DropdownButtonFormField<String>(
                  decoration: _inputDecoration('Incident Type'),
                  dropdownColor: Colors.white,
                  items: _incidentTypes
                      .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type,
                              style: const TextStyle(color: Colors.black87))))
                      .toList(),
                  onChanged: (value) => setState(() => _incidentType = value),
                  validator: (value) => value == null ? 'Please select incident type' : null,
                ),
                const SizedBox(height: 20),

                // 2. Number of People
                TextFormField(
                  decoration: _inputDecoration('No. of People Affected'),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.black87),
                  onSaved: (value) => _numberOfPeople = int.tryParse(value ?? '0'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter number of people';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),

                // 3. Severity
                const Text('Severity (Tap to Select)',
                    style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const SizedBox(height: 12),
                _buildSeveritySelector(),
                const SizedBox(height: 30),

                // 4. Supply Needs
                const Text('Urgent Supply Needs',
                    style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  color: Colors.grey.shade50,
                  child: Column(
                    children: [
                      _buildCheckboxTile('Food', _needsFood, (val) => _needsFood = val),
                      _buildCheckboxTile('Water', _needsWater, (val) => _needsWater = val),
                      _buildCheckboxTile('Medicine', _needsMedicine, (val) => _needsMedicine = val),
                      _buildCheckboxTile('Sanitary Napkins', _needsSanitaryNapkins, (val) => _needsSanitaryNapkins = val),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Location Status
                if (_currentPosition != null)
                  Text(
                    'Location Acquired: ${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}',
                    style: TextStyle(
                      color: Colors.green.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  const Text('Acquiring Location...', style: TextStyle(color: Colors.orange)),
                
                const SizedBox(height: 10),
                
                Text(
                  'Timestamp: $_timestamp',
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),

                const SizedBox(height: 40),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: _submitReport,
                    child: const Text('SUBMIT REPORT'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  // Helper widget for CheckboxListTile to match the clean design
  Widget _buildCheckboxTile(String title, bool value, Function(bool) onChanged) {
    return CheckboxListTile(
      title: Text(title, style: const TextStyle(color: Colors.black87)),
      value: value,
      activeColor: Colors.orange.shade700,
      checkColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      onChanged: (val) => setState(() => onChanged(val ?? false)),
    );
  }
}