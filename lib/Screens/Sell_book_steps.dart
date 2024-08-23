import 'package:flutter/material.dart';

class SellBookStepsPage extends StatefulWidget {
  @override
  _SellBookStepsPageState createState() => _SellBookStepsPageState();
}

class _SellBookStepsPageState extends State<SellBookStepsPage> {
  bool _isTermsAccepted = false; // Variable to manage checkbox state

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Image.asset(
            "assets/bookyard_text.png",
            color: Colors.white,
            width: MediaQuery.of(context).size.width * 0.60,
          ),
        ),
        backgroundColor: Color(0xff73673d),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
        actions: [Container()], // Add this to ensure there's no extra padding or widgets in the AppBar
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Steps to Sell Your Book',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'Metropolis',
              ),
            ),
            SizedBox(height: 16),
            _buildStep(
              imagePath: 'assets/registration.png',
              stepNumber: 'Step 1',
              stepDescription:
              'Fill in all the details about your book and submit the form to list it for sale.',
            ),
            Divider(
              thickness: 2,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            _buildStep(
              imagePath: 'assets/notification.png',
              stepNumber: 'Step 2',
              stepDescription:
              'When a buyer expresses interest in your book, you will receive a notification.',
            ),
            Divider(
              thickness: 2,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            _buildStep(
              imagePath: 'assets/clock.png',
              stepNumber: 'Step 3',
              stepDescription:
              'Our team will coordinate with you to schedule a time and place for book delivery.',
            ),
            Divider(
              thickness: 2,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            _buildStep(
              imagePath: 'assets/payment-method.png',
              stepNumber: 'Step 4',
              stepDescription:
              'After your book is delivered to the buyer, you will receive the payment.',
            ),
            Spacer(), // Pushes the checkbox and button to the bottom
            Row(
              children: [
                Theme(
                  data: ThemeData(
                    checkboxTheme: CheckboxThemeData(
                      checkColor: MaterialStateProperty.all(Colors.white),
                      fillColor: MaterialStateProperty.resolveWith<Color>(
                            (Set<MaterialState> states) {
                          if (states.contains(MaterialState.selected)) {
                            return Color(0xff73673d); // Checked color
                          }
                          return Colors.white; // Unchecked color
                        },
                      ),
                    ),
                  ),
                  child: Checkbox(
                    value: _isTermsAccepted,
                    onChanged: (bool? value) {
                      setState(() {
                        _isTermsAccepted = value ?? false;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: Text(
                    'I accept the terms and conditions.',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Metropolis',
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16), // Adds space between checkbox and button
            ElevatedButton(
              onPressed: _isTermsAccepted
                  ? () {
                // Handle button press action here
                // For example: Navigate to another page or show a dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Proceeding to the next step')),
                );
              }
                  : null, // Disable button if terms are not accepted
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xff73673d), // Button color
                padding: EdgeInsets.symmetric(vertical: 16.0),
              ),
              child: Center(
                child: Text(
                  'Next',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep({
    required String imagePath,
    required String stepNumber,
    required String stepDescription,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          imagePath,
          width: 30, // Adjust size as needed
          height: 50,
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stepNumber,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Metropolis',
                ),
              ),
              SizedBox(height: 4),
              Text(
                stepDescription,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Metropolis',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
