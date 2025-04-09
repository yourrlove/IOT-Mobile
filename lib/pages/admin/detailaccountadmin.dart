import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fe/pages/admin/fetchimageadmin.dart';
import 'package:fe/pages/admin/insertimageadmin.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DetailAccountAdmin extends StatefulWidget {
  final Map<String, dynamic> accountDetails;

  DetailAccountAdmin({required this.accountDetails});

  @override
  _DetailAccountAdminState createState() => _DetailAccountAdminState();
}

class _DetailAccountAdminState extends State<DetailAccountAdmin> {
  final apiBaseUrl = dotenv.env['API_BASE_URL'] ?? '';

  // Controllers for text fields
  late TextEditingController _passwordController;
  late TextEditingController _nameController;
  late TextEditingController _emailController;

  // Variables for dropdown selections
  String? _selectedRole;

  @override
  void initState() {
    super.initState();

    // Initialize controllers and dropdown values with existing data
    _passwordController = TextEditingController(text: ""); // Leave password blank for security
    _nameController = TextEditingController(text: widget.accountDetails['name']);
    _emailController = TextEditingController(text: widget.accountDetails['email']);

    _selectedRole = widget.accountDetails['role'];
  }

  @override
  void dispose() {
    // Dispose controllers to free resources
    _passwordController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _updateDetails() async {
    try {
      // Update Account Data
      final accountUrl = Uri.parse('$apiBaseUrl/updateaccountusername/${widget.accountDetails['username']}');
      final accountBody = {
        'role': _selectedRole,
        'password': _passwordController.text.isNotEmpty ? _passwordController.text : null,
        'name': _nameController.text,
        'email': _emailController.text,
      };
      final accountResponse = await http.put(
        accountUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(accountBody),
      );

      if (accountResponse.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Details updated successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update details')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Person: ${widget.accountDetails['username']}'),
      ),
      body: SingleChildScrollView( // Wrap entire content in a scrollable area
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Account Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                items: ['admin', 'user'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedRole = newValue!;
                  });
                },
                decoration: InputDecoration(labelText: 'Role'),
              ),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              SizedBox(height: 20),
              Text('Member Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Name'),
              ),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email'),
              ),

              ElevatedButton(
                onPressed: _updateDetails,
                child: Text('Update'),
              ),

              Text('Image Detail', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),

              Container(
                height: 180, // Adjust this height as needed
                child: FetchFaceImagesPage(
                  accountId: widget.accountDetails['id'].toString(),
                ),
              ),
              SizedBox(height: 20),
              Container(
                height: 300, // Adjust this height as needed
                child: InsertImage(
                  accountId: widget.accountDetails['id'].toString(),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}