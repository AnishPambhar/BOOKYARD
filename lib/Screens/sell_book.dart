import 'package:book_yard/common/bottom_NavigationBar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class UploadBookPage extends StatefulWidget {
  @override
  _UploadBookPageState createState() => _UploadBookPageState();
}

class _UploadBookPageState extends State<UploadBookPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _publisherController = TextEditingController();
  final _mrpController = TextEditingController();
  final _priceController = TextEditingController();
  final _pagesController = TextEditingController();
  final _languageController = TextEditingController();
  final _bindingController = TextEditingController();

  List<XFile?> _bookCovers = List.generate(5, (_) => null);
  final bookCollection = FirebaseFirestore.instance.collection('books');
  List<String> _keywords = [];
  final TextEditingController _keywordController = TextEditingController();
  Future<void> _pickImage(int index) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _bookCovers[index] = pickedFile;
      });
    }
  }

  Future<String?> _uploadImage(File file, String fileName) async {
    try {
      final storageRef =
          FirebaseStorage.instance.ref().child('book_covers/$fileName');
      final uploadTask = storageRef.putFile(file);
      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      _showErrorDialog('Failed to upload image: $e');
      return null;
    }
  }
  Future<void> _submitBookDetails() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showErrorDialog('You must be signed in to upload images.');
      return;
    }

    EasyLoading.show(status: 'Uploading...');

    // Check if all required book cover images are uploaded
    if (_bookCovers.where((image) => image == null).length > 2) {
      EasyLoading.dismiss();
      _showErrorDialog('Please upload all required book cover images.');
      return;
    }

    try {
      // Upload images to Firebase Storage
      final imageUrls = await Future.wait(
        _bookCovers.asMap().entries.map((entry) async {
          final index = entry.key;
          final file = entry.value;
          if (file != null) {
            final fileName =
                'cover_${index + 1}_${DateTime.now().millisecondsSinceEpoch}.jpg';
            return await _uploadImage(File(file.path), fileName);
          }
          return null;
        }),
      );

      // Generate a unique book ID
      final bookName = _titleController.text.trim();
      final bookId = _generateBookId(bookName);

      // Prepare book details including the user ID (uid)
      final bookDetails = {
        'bookId': bookId, // Add the unique book ID
        'uid': user.uid, // Include the user ID
        'title': _titleController.text,
        'author': _authorController.text,
        'publisher': _publisherController.text,
        'mrp': _mrpController.text,
        'price': _priceController.text,
        'pages': _pagesController.text,
        'language': _languageController.text,
        'binding': _bindingController.text,
        'keyword': _keywords,
        'createdAt': Timestamp.now(),
        'coverUrls': imageUrls, // Save the image URLs
        'conditioncheck': false,
        'reject': false,
        'selled': false,
        'scheduled': false,
        'handover': false,
        'payment': false,
      };

      // Add book details to Firestore
      await bookCollection.doc(bookId).set(bookDetails);

      EasyLoading.showSuccess('Book details submitted successfully');

      // Clear form fields
      _titleController.clear();
      _authorController.clear();
      _publisherController.clear();
      _mrpController.clear();
      _priceController.clear();
      _pagesController.clear();
      _languageController.clear();
      _bindingController.clear();
      setState(() {
        _bookCovers = List.generate(5, (_) => null); // Clear book cover images
      });

      // Navigate to BottomNavigationBar page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => BottomBar()),
      );

    } catch (e) {
      EasyLoading.dismiss();
      _showErrorDialog(e.toString());
    }
  }

// Function to generate a unique book ID
  String _generateBookId(String bookName) {
    final prefix =
        bookName.isNotEmpty ? bookName.substring(0, 2).toUpperCase() : 'NN';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '$prefix-$timestamp';
  }

  void _showErrorDialog(String errorMessage) {
    showCupertinoDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            'Error',
            style: TextStyle(
              color: CupertinoColors.destructiveRed,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(
              errorMessage,
              style: TextStyle(
                fontSize: 16,
              ),
            ),
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              child: Text(
                'OK',
                style: TextStyle(
                  color: CupertinoColors.activeBlue,
                  fontSize: 16,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showCupertinoConfirmationDialog(BuildContext context) async {
    return showCupertinoDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            'Confirm Submission',
            style: TextStyle(
              color: Color(0xff73673d),
              fontSize: 20,
              fontFamily: 'Metropolis',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Are you sure you want to submit this book for selling on this app?',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Have you read and agreed to all terms and conditions?',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 16,
                  fontFamily: 'Metropolis',
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            CupertinoDialogAction(
              child: Text(
                'Submit',
                style: TextStyle(
                  color: Color(0xff73673d),
                  fontSize: 16,
                  fontFamily: 'Metropolis',
                ),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                _submitBookDetails();
              },
            ),
          ],
        );
      },
    );
  }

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
        iconTheme: IconThemeData(color: Colors.white),
        actions: [Container()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Book Details',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Metropolis',
                ),
              ),
              // SizedBox(height: 8),
              Text(
                'Please fill in the details below:',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                  fontFamily: 'Metropolis',
                ),
              ),
              SizedBox(height: 16),
              Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: _titleController,
                        labelText: 'Book Name',
                        hintText: 'Enter the book name',
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter the book name'
                            : null,
                      ),
                      SizedBox(height: 16),
                      _buildTextField(
                        controller: _authorController,
                        labelText: 'Author Name',
                        hintText: 'Enter the author\'s name',
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter the author\'s name'
                            : null,
                      ),
                      SizedBox(height: 16),
                      _buildTextField(
                        controller: _publisherController,
                        labelText: 'Publisher Name',
                        hintText: 'Enter the publisher\'s name',
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter the publisher\'s name'
                            : null,
                      ),
                      SizedBox(height: 16),
                      _buildTextField(
                        controller: _mrpController,
                        labelText: 'MRP',
                        hintText: 'Enter the MRP',
                        keyboardType: TextInputType.number,
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter the MRP'
                            : null,
                      ),
                      SizedBox(height: 16),
                      _buildTextField(
                        controller: _priceController,
                        labelText: 'Price',
                        hintText: 'Enter the price',
                        keyboardType: TextInputType.number,
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter the price'
                            : null,
                      ),
                      SizedBox(height: 16),
                      _buildTextField(
                        controller: _pagesController,
                        labelText: 'Pages',
                        hintText: 'Enter the number of pages',
                        keyboardType: TextInputType.number,
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter the number of pages'
                            : null,
                      ),
                      SizedBox(height: 16),
                      _buildTextField(
                        controller: _languageController,
                        labelText: 'Language',
                        hintText: 'Enter the language',
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter the language'
                            : null,
                      ),
                      SizedBox(height: 16),
                      _buildKeywordInputField(),
                      SizedBox(height: 16),
                      _buildKeywordChips(),
                    ],
                  )),

              SizedBox(height: 24),

              // Image Grid with Labels
              Text(
                'Book Cover Images',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Metropolis',
                ),
              ),
              // SizedBox(height: 8),
              Text(
                'Please upload all book cover images below:',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                  fontFamily: 'Metropolis',
                ),
              ),
              SizedBox(height: 16),
              _buildImageGrid(),
              SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: () {
                  // _showCupertinoConfirmationDialog(context);
                  if (_formKey.currentState!.validate()) {
                    _showCupertinoConfirmationDialog(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xff73673d), // Button color
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                ),
                child: Center(
                  child: Text(
                    'Submit',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildKeywordInputField() {
    return TextFormField(
      controller: _keywordController,
      decoration: InputDecoration(
        labelText: 'Which Filde use this Book',
        hintText: 'Enter a keyword and press submit',
        hintStyle: TextStyle(color: Colors.grey[600]), // Hint text color
        labelStyle: TextStyle(color: Colors.black87), // Label text color
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
          BorderSide(color: Color(0xff73673d)), // Border color when focused
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
          BorderSide(color: Color(0xff73673d)), // Border color when enabled
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      ),
      onFieldSubmitted: (value) {
        if (value.isNotEmpty) {
          setState(() {
            _keywords.add(value); // Add the entered keyword
            _keywordController.clear(); // Clear the input for the next keyword
          });
        }
      },
    );
  }

  // Method to display the entered keywords as chips
  Widget _buildKeywordChips() {
    return Wrap(
      spacing: 8.0,
      children: _keywords.map((keyword) {
        return Chip(
          label: Text(
            '$keyword',
            style: TextStyle(
              color: Colors.black, // Text color
              fontWeight: FontWeight.w600,
              fontFamily: 'Metropolis',
            ),
          ),
          deleteIcon: Icon(Icons.close, color: Color(0xff73673d)), // Color of the delete icon
          onDeleted: () {
            setState(() {
              _keywords.remove(keyword); // Remove the chip if the delete icon is pressed
            });
          },
          shape: StadiumBorder(
            side: BorderSide(
              color: Color(0xff73673d), // Border color
              width: 1.5,               // Border width
            ),
          ),
          backgroundColor: Colors.transparent, // Optional: Make the background transparent
        );
      }).toList(),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    int maxLines = 1,
    required FormFieldValidator<String> validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      cursorColor: Color(0xff73673d), // Cursor color
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[600]), // Hint text color
        labelStyle: TextStyle(color: Colors.black87), // Label text color
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              BorderSide(color: Color(0xff73673d)), // Border color when focused
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              BorderSide(color: Color(0xff73673d)), // Border color when enabled
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      ),
      validator: validator,
    );
  }

  Widget _buildImageGrid() {
    final labels = [
      'Front View',
      'Back View',
      'Side View',
      'Top View',
      'Bottom View',
    ];

    return GridView.builder(
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: 5,
      itemBuilder: (context, index) {
        final image = _bookCovers[index];
        return GestureDetector(
          onTap: () => _pickImage(index),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey),
            ),
            child: Column(
              children: [
                Expanded(
                  child: image != null
                      ? Image.file(
                          File(image.path),
                          fit: BoxFit.cover,
                          width: double.infinity,
                        )
                      : Center(
                          child: Icon(Icons.add_a_photo,
                              size: 40, color: Colors.grey),
                        ),
                ),
                SizedBox(height: 8),
                Text(
                  labels[index],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Metropolis',
                    color: Color(0xff73673d),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
