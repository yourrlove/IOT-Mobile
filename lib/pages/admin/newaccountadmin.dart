import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fe/pages/admin/addimageadmin.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class NewAccAdmin extends StatefulWidget {
  const NewAccAdmin({Key? key}) : super(key: key);
  static String routeName = "/newaccount_admin";

  @override
  _NewAccAdminState createState() => _NewAccAdminState();
}

class _NewAccAdminState extends State<NewAccAdmin> {
  final apiBaseUrl = dotenv.env['API_BASE_URL'] ?? '';

  final _formKey = GlobalKey<FormState>();

  // TextEditingControllers for form fields
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  String role = 'admin';
  String status = '';
  String positionId = '';
  bool isLoading = false;
  List<Map<String, dynamic>> positions = []; // To store positions from the API

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // Dispose controllers when not needed
    usernameController.dispose();
    passwordController.dispose();
    nameController.dispose();
    addressController.dispose();
    phoneNumberController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> createAccountAndMember() async {
    setState(() => isLoading = true);

    try {
      final accountResponse = await http.post(
        Uri.parse('$apiBaseUrl/signUp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': usernameController.text,
          'password': passwordController.text,
          'role': role,
          'email': emailController.text,
          'name': nameController.text,
        }),
      );

      if (accountResponse.statusCode != 200) {
        final error = jsonDecode(accountResponse.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error['message'] ?? 'Failed to create account.')),
        );
        return;
      }

      final accountData = jsonDecode(accountResponse.body);
      final memberId = accountData['account_id'].toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(accountData['message'] ?? 'Member created successfully!')),
      );
      Future.delayed(Duration(seconds: 2), () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AddImage(memberId: memberId)),
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred. Please try again.')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Person')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text('Account Information',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 20),
              TextFormField(
                controller: usernameController, // Use controller
                decoration: InputDecoration(labelText: 'Username'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter a username';
                  }
                  if (value.length < 4) {
                    return 'Username must be at least 4 characters long';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: passwordController, // Use controller
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter a password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters long';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: 'Role'),
                value: role,
                items: ['admin', 'user']
                    .map((role) => DropdownMenuItem(
                  value: role,
                  child: Text(role),
                ))
                    .toList(),
                onChanged: (value) => setState(() => role = value!),
              ),
              SizedBox(height: 20),
              Text('Member Information',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              TextFormField(
                controller: nameController, // Use controller
                decoration: InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter a name';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: emailController, // Use controller
                decoration: InputDecoration(labelText: 'Email'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter an email address';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () {
                  if (_formKey.currentState!.validate()) {
                    createAccountAndMember();
                  }
                },
                child: isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Add new person'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
