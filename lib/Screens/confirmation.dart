import 'package:book_yard/common/round_button.dart';
import 'package:book_yard/common/round_textfield.dart';
import 'package:flutter/material.dart';

class Confirmation extends StatefulWidget {
  const Confirmation({Key? key}) : super(key: key);

  @override
  State<Confirmation> createState() => _ConfirmationState();
}

class _ConfirmationState extends State<Confirmation> {
  TextEditingController txtName = TextEditingController();
  TextEditingController txtMobile = TextEditingController();

  TimeOfDay _selectedTime = TimeOfDay.now();

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              hourMinuteTextColor: Color(0xFF73673D),
              dialHandColor: Color(0xFF73673D),
              dialBackgroundColor: Colors.white,
              entryModeIconColor: Color(0xFF73673D),
              helpTextStyle: TextStyle(color: Color(0xFF73673D)),
              dayPeriodTextColor: MaterialStateColor.resolveWith(
                (states) => states.contains(MaterialState.selected)
                    ? Colors.white
                    : Color(0xFF73673D),
              ),
              hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Color(0xFF73673D)),
              ),
            ),
            colorScheme: ColorScheme.light(
              primary: Colors.grey,
              onPrimary: Colors.white,
              onSurface: Color(0xFF73673D),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Color(0xFF73673D),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedTime)
      setState(() {
        _selectedTime = picked;
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Image.asset(
                  "assets/confirmation.png",
                  height: MediaQuery.of(context).size.height * 0.17,
                ),
              ),
            ),
            Text(
              "Are You Sure\nBuy This Book ??",
              textAlign: TextAlign.center, // Center the text horizontally
              style: TextStyle(
                fontFamily: 'Metropolis',
                color: Color(0xff73673d),
                fontWeight: FontWeight.bold,
                fontSize: 40,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20,right: 20,top:30),
              child: RoundTextfield(
                hintText: "Name",
                controller: txtName,
              ),
            ),
            const SizedBox(
              height: 25,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20,right: 20),
              child: RoundTextfield(
                hintText: "WhatsApp No",
                controller: txtMobile,
                keyboardType: TextInputType.phone,
              ),
            ),
            // Text(
            //   " So ,Please Select your time \n Which time take your  book ",
            //   textAlign: TextAlign.center, // Center the text horizontally
            //   style: TextStyle(
            //     fontFamily: 'Metropolis',
            //     color: Color(0xff73673d),
            //     fontWeight: FontWeight.bold,
            //     fontSize: 20,
            //   ),
            // ),
            // Padding(
            //   padding: const EdgeInsets.only(top: 30),
            //   child: InkWell(
            //     onTap: () => _selectTime(context),
            //     child: Container(
            //       height: 50,
            //       width: 150,
            //       decoration: BoxDecoration(
            //         color: Color(0xff73673d),
            //         borderRadius: BorderRadius.all(Radius.circular(25)),
            //       ),
            //       child: Center(
            //           child: Text(
            //         "Select",
            //         style: TextStyle(
            //           fontWeight: FontWeight.bold,
            //           color: Colors.white,
            //           fontSize: 16,
            //         ),
            //       )),
            //     ),
            //   ),
            // ),
            Padding(
              padding: const EdgeInsets.only(top: 20, left: 10, right: 10),
              child: Text(
                'Please Fill This Detail And  confirm your booking. You will receive a confirmation And Time and place message on WhatsApp in a few hours.',
                style: TextStyle(
                    fontSize: 17,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 150, left: 25, right: 25),
              child: RoundButton(
                title: "Confirma",
                onPressed: () {
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => const LoginView(),
                  //   ),
                  // );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
