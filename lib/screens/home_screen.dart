// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'report_form_screen.dart'; // Make sure this file exists
// Removed: import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  final String respondentId; // Added respondentId
  const HomeScreen({super.key, required this.respondentId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  String name = '';
  String email = '';
  bool _loading = true;

  // Animation for the pulsing effect
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _fetchUserData();

    // Initialize the Animation Controller for the emergency button
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserData() async {
    final doc = await FirebaseFirestore.instance
        .collection('respondents')
        .doc(widget.respondentId)
        .get();

    if (!mounted) return;

    setState(() {
      final data = doc.data();
      name = data?['name'] ?? 'Responder';
      email = data?['email'] ?? '';
      _loading = false;
    });
  }

  void _navigateToReportForm(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ReportFormScreen(),
      ),
    );
  }
  
  // Custom styled Emergency Contact widget (Now purely informational)
  Widget _buildEmergencyContact() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      // Removed InkWell wrapper
      child: Card(
        elevation: 8, // Added elevation for elegance
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'National Emergency Hotline',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '119',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Removed _makePhoneCall method

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Colors.orange.shade700; 

    return Scaffold(
      backgroundColor: Colors.white, 
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: accentColor),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // --- Elegant Header Section with Gradient ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 20, bottom: 40),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.orange.shade50, Colors.white],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // 1. Circular Logo
                        Container(
                          height: 80,
                          width: 80,
                          decoration: BoxDecoration(
                            color: Colors.white, 
                            shape: BoxShape.circle, 
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Image.asset(
                              'assets/images/Logo.png',
                              height: 50,
                              width: 50,
                              errorBuilder: (context, error, stackTrace) => Text(
                                'ResQ',
                                style: TextStyle(
                                  color: accentColor, 
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 2. Welcome Text 
                        Text(
                          'Welcome, $name',
                          style: TextStyle(
                            color: accentColor, 
                            fontSize: 26, 
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            'Your portal for critical incident reporting. Prepared for any scenario.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black54, 
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40), 

                  // 3. Circular Emergency Button 
                  Center(
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: InkWell(
                        onTap: () => _navigateToReportForm(context),
                        borderRadius: BorderRadius.circular(100),
                        child: Container(
                          height: 180, 
                          width: 180,
                          decoration: BoxDecoration(
                            color: Colors.red.shade700, 
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.7),
                                spreadRadius: 5,
                                blurRadius: 15, 
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.warning_amber, color: Colors.white, size: 50),
                                SizedBox(height: 5),
                                Text(
                                  'REPORT NOW',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 50), 

                  // 4. Offline Info
                   Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Offline-First System: Data is secured locally and synced when network is detected.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600, 
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  
                  const Spacer(), 

                  // 5. Elegant Emergency Contact Section (Informational)
                  _buildEmergencyContact(),
                  const SizedBox(height: 20),
                ],
              ),
      ),
    );
  }
}