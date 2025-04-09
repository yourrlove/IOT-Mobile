import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'dart:async';
import 'package:flutter/foundation.dart';

class InsertImage extends StatefulWidget {
  final String accountId;

  InsertImage({required this.accountId});

  @override
  _InsertImageAdminState createState() => _InsertImageAdminState();
}

class _InsertImageAdminState extends State<InsertImage> {
  final apiBaseUrl = dotenv.env['API_BASE_URL'] ?? '';
  final ImagePicker _picker = ImagePicker();
  String _base64Image = '';
  bool _isLoading = false;
  bool _isUploaded = false;
  bool _isLimitReached = false;

  @override
  void initState() {
    super.initState();
    _checkImageCount();
  }


  Future<void> _checkImageCount() async {
    final response = await http.get(Uri.parse('$apiBaseUrl/getimagebyID/${widget.accountId}'));

    if (response.statusCode == 200) {
      final List<dynamic> images = jsonDecode(response.body);
      if (images.length >= 15) {
        setState(() {
          _isLimitReached = true;
        });
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _base64Image = base64Encode(bytes);
        _isUploaded = false; // Reset to allow re-uploading
      });
    }
  }

  Future<void> _uploadImage() async {
    if (_base64Image.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    final response = await http.post(
      Uri.parse('$apiBaseUrl/register-face'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'base64Image': _base64Image,
        'account_id': widget.accountId,
      }),
    );

    setState(() {
      _isLoading = false;
    });

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'] ?? 'Image uploaded successfully!')),
      );
      setState(() {
        _isUploaded = true;
        _base64Image = '';
      });
    } else {
      final error = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error['message'] ?? 'Failed to upload image')),
      );
    }
  }

  void _removeImage() {
    setState(() {
      _base64Image = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLimitReached) {
      return Scaffold(
        body: Center(
          child: Text(
            'Image limit reached (15). Cannot add more images.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
          ),
        ),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add an Image',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: Icon(Icons.photo_library, color: Colors.white, size: 17),
                    label: Text('Add face from gallery', style: TextStyle(color: Colors.white, fontSize: 12)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  ),
                ],
              ),
              SizedBox(height: 20),
              if (_base64Image.isNotEmpty)
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.memory(base64Decode(_base64Image), width: double.infinity, height: 200, fit: BoxFit.cover),
                      ),
                      TextButton.icon(
                        onPressed: _removeImage,
                        icon: Icon(Icons.delete, color: Colors.red),
                        label: Text('Remove Image', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: 20),
              if (_base64Image.isNotEmpty && !_isUploaded)
                ElevatedButton(
                  onPressed: _isLoading ? null : _uploadImage,
                  child: _isLoading
                      ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(color: Colors.white), SizedBox(width: 10), Text('Uploading...')])
                      : Text('Upload Face', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(minimumSize: Size(400, 50), backgroundColor: Colors.deepPurple),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
