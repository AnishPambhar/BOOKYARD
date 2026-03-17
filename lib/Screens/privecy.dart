import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Import url_launcher package

class PrivacyPolicyPage extends StatelessWidget {
  final String email = 'booyard@gmail.com';
  final String phone = '+919737542910';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text('Privacy Policy', style: TextStyle(fontFamily: 'Metropolis',color: Colors.white)),
        backgroundColor: Color(0xFF73673D),
        iconTheme: IconThemeData(color: Colors.white),// AppBar color
      ),
      body: Container(
        color: Color(0xFFf4f4f4), // Light background color for the body
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Header section
              _buildHeaderSection(),
              SizedBox(height: 16.0),
              // Policy sections in cards
              _buildPolicyCard(
                title: 'Information We Collect',
                content:
                    'We collect personal information such as your name, email address, phone number, and book details to process sales and purchases.',
              ),
              _buildPolicyCard(
                title: 'How We Use Your Information',
                content:
                    'Your information is used to facilitate transactions, process payments, and improve your experience in our app.',
              ),
              _buildPolicyCard(
                title: 'Sharing Your Information',
                content:
                    'We do not sell your personal information. However, we may share your data with third-party service providers to complete transactions.',
              ),
              _buildPolicyCard(
                title: 'Data Security',
                content:
                    'We take precautions to safeguard your information, but no method of data transmission is completely secure.',
              ),
              _buildPolicyCard(
                title: 'Commission and Payments',
                content:
                    'A 10% commission is deducted from each sale. The remaining amount is transferred to the seller once the buyer collects the book.',
              ),
              _buildContactCard(), // Using a separate widget for the contact card
            ],
          ),
        ),
      ),
    );
  }

  // Header section with app name
  Widget _buildHeaderSection() {
    return Card(
      color: Color(0xFF73673D), // Primary color for header card
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy Policy',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Metropolis', // Apply Metropolis font
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Effective Date: 12/10/2024',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                fontFamily: 'Metropolis', // Apply Metropolis font
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build each policy section as a card
  Widget _buildPolicyCard({required String title, required String content}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color:
                    Color(0xFF73673D), // Use the primary color for the titles
                fontFamily: 'Metropolis', // Apply Metropolis font
              ),
            ),
            SizedBox(height: 8.0),
            Text(
              content,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[800], // Darker text color for readability
                fontFamily: 'Metropolis', // Apply Metropolis font
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Function to launch email app
  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Support Request', // Add a default subject
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      throw 'Could not launch $emailUri';
    }
  }

  // Function to launch phone dialer
  Future<void> _launchPhone() async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: phone,
    );
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      throw 'Could not launch $phoneUri';
    }
  }

  // Contact card with email and phone
  Widget _buildContactCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contact Us',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color:
                    Color(0xFF73673D), // Use the primary color for the titles
                fontFamily: 'Metropolis', // Apply Metropolis font
              ),
            ),
            SizedBox(height: 8.0),
            GestureDetector(
              onTap: _launchEmail,
              child: Text(
                email,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.blue, // Email link color
                  decoration: TextDecoration.underline,
                  fontFamily: 'Metropolis', // Apply Metropolis font
                ),
              ),
            ),
            SizedBox(height: 8.0),
            GestureDetector(
              onTap: _launchPhone,
              child: Text(
                phone,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.blue, // Phone link color
                  decoration: TextDecoration.underline,
                  fontFamily: 'Metropolis', // Apply Metropolis font
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
