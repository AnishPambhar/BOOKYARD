import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileEditPage extends StatefulWidget {
  @override
  _ProfileEditPageState createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late String displayName;
  late String email;
  late String phoneNumber;
  late String profileImageUrl;
  bool isEditing = false;
  bool isLoading = false;
  File? _image;
  final picker = ImagePicker();

  // Controllers for text fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    displayName = '';
    email = '';
    phoneNumber = '';
    profileImageUrl = '';
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      var userData = userDoc.data() as Map<String, dynamic>;

      setState(() {
        displayName = userData['name'] ?? 'User';
        email = userData['email'] ?? 'Email not provided';
        phoneNumber = userData['mobile'] ?? 'Phone not provided';
        profileImageUrl = userData['profileImageUrl'] ?? '';

        // Initialize text controllers with current values
        _nameController.text = displayName;
        _phoneNumberController.text = phoneNumber;
      });
    } catch (e) {
      // Handle errors
      print('Error fetching user data: $e');
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        isLoading = true; // Start loading
      });
      await _uploadImage();
    }
  }

  Future<void> _uploadImage() async {
    if (_image == null) return;

    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    FirebaseStorage storage = FirebaseStorage.instance;
    Reference ref = storage.ref().child('profile_images/${user.uid}.jpg');

    // Delete old image if exists
    if (profileImageUrl.isNotEmpty) {
      try {
        await FirebaseStorage.instance.refFromURL(profileImageUrl).delete();
      } catch (e) {
        // Handle deletion error
        print('Error deleting old image: $e');
      }
    }

    try {
      await ref.putFile(_image!);
      String newImageUrl = await ref.getDownloadURL();

      setState(() {
        profileImageUrl = newImageUrl;
      });
    } catch (e) {
      // Handle upload error
      print('Error uploading image: $e');
    } finally {
      setState(() {
        isLoading = false; // Stop loading
      });
    }
  }

  Future<void> _saveProfile() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      isLoading = true; // Start loading indicator
    });

    try {
      // Update user profile in Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'name': _nameController.text,
        'mobile': _phoneNumberController.text,
      });

      // If profile image was updated, update its URL in Firestore
      if (profileImageUrl.isNotEmpty) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'profileImageUrl': profileImageUrl,
        });
      }
    } catch (e) {
      // Handle errors
      print('Error updating profile: $e');
    } finally {
      setState(() {
        isLoading = false; // Stop loading indicator
        isEditing = false; // Exit editing mode
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.9, -0.9),
            radius: 2,
            colors: [
              Color(0xff73673d),
              Color(0xff6d5b3f),
              Color(0xff5c4a3b),
              Color(0xff4b3a2b),
            ],
            stops: [0.25, 0.55, 0.75, 1],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: AppBar(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        leading: IconButton(
                          icon: Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                        title: Text(
                          "Profile",
                          style: TextStyle(color: Colors.white),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              setState(() {
                                if (isEditing) {
                                  _saveProfile();
                                } else {
                                  isEditing = !isEditing;
                                }
                              });
                            },
                            child: Text(
                              isEditing ? "Save" : "Edit",
                              style: TextStyle(color: Colors.purple[200]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Profile section
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[200],
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.transparent,
                            backgroundImage: profileImageUrl.isNotEmpty
                                ? NetworkImage(profileImageUrl)
                                : null,
                            child: profileImageUrl.isEmpty
                                ? Icon(Icons.person, size: 50, color: Colors.grey[700])
                                : null,
                          ),
                        ),
                        if (isLoading)
                          Positioned(
                            child: CircularProgressIndicator(
                              color: Color(0xff73673d),
                              strokeWidth: 4.0,
                            ),
                          ),
                        if (isEditing)
                          Positioned(
                            bottom: 1,
                            right: 5,
                            child: Container(
                              width: 35,
                              height: 35,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Color(0xff73673d),
                                    width: 1
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    spreadRadius: 2,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                icon: Icon(Icons.camera_alt, color: Color(0xff73673d), size: 19),
                                onPressed: _pickImage,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          isEditing ? '' : displayName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          isEditing ? '' : email,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Divider(color: Colors.white70),
                    // Form Section
                    profileDetailItem(
                        "Name", displayName, controller: _nameController,
                        isEditing: isEditing),
                    Divider(color: Colors.white70),
                    // profileDetailItem(
                    //     "Date of birth", "Date of birth", isEditing: isEditing),
                    // Divider(color: Colors.white70),
                    profileDetailItem("Phone number", phoneNumber,
                        controller: _phoneNumberController,
                        isEditing: isEditing),
                    Divider(color: Colors.white70),
                    // profileDetailItem("Gender", "Female", isEditing: isEditing),
                    // Divider(color: Colors.white70),
                    // profileDetailItem("Email", email, isEditing: isEditing),
                    // Divider(color: Colors.white70),
                    // profileDetailItem(
                    //     "Password", "Change password", isLink: true,
                    //     isEditing: isEditing),

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget profileDetailItem(
      String label,
      String value, {
        bool isLink = false,
        bool isEditing = false,
        TextEditingController? controller,
        bool obscureText = false,
        TextInputType keyboardType = TextInputType.text,
        String hintText = '',
        Function()? onEditTap, // Function to handle editing
        Function()? onChangePasswordTap, // Function to handle password change
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (!isEditing)
            Text(
              label,
              style: TextStyle(color: Colors.white),
            ),
          if (isEditing)
            Expanded(
              child: TextFormField(
                controller: controller,
                obscureText: obscureText,
                keyboardType: keyboardType,
                cursorColor: Colors.brown,
                decoration: InputDecoration(
                  hintText: label,
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                ),
                style: TextStyle(color: Colors.black),
              ),
            )
          else
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(color: Colors.white70),
              ),
            ),
          // Display a button only for password change
          if (label.toLowerCase() == 'password')
            TextButton(
              onPressed: onChangePasswordTap, // Change Password action
              child: Text(
                "Change Password",
                style: TextStyle(color: Colors.purple[200]),
              ),
            )
          else if (isLink)
            TextButton(
              onPressed: onEditTap, // Trigger the edit action for other fields
              child: Text(
                "Edit",
                style: TextStyle(color: Colors.purple[200]),
              ),
            ),
        ],
      ),
    );
  }


}
