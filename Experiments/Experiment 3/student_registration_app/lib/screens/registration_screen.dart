import 'package:flutter/material.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  // GlobalKey to identify and validate Form
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // TextEditingControllers for text fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // State variables for form controls
  String gender = 'Male'; // Radio selection default

  // Checkboxes for course/skills
  bool flutterSelected = true;
  bool dartSelected = true;
  bool pythonSelected = false;

  // Slider for Age
  double age = 20.0;

  // Switch for preferences
  bool hostelRequired = false;
  bool transportRequired = false;

  // State to hold submitted data
  Map<String, dynamic>? submittedData;

  void submitForm() {
    // Check if form fields pass validation
    if (formKey.currentState!.validate()) {
      // Check if at least one skill is selected
      if (!flutterSelected && !dartSelected && !pythonSelected) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select at least one course/skill.')),
        );
        return;
      }

      // Collect selected skills
      List<String> skills = [];
      if (flutterSelected) skills.add('Flutter');
      if (dartSelected) skills.add('Dart');
      if (pythonSelected) skills.add('Python');

      setState(() {
        submittedData = {
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'phone': phoneController.text.trim(),
          'gender': gender,
          'skills': skills.join(', '),
          'age': age.toInt().toString(),
          'hostel': hostelRequired ? 'Yes' : 'No',
          'transport': transportRequired ? 'Yes' : 'No',
        };
      });
    }
  }

  void resetForm() {
    formKey.currentState?.reset();
    nameController.clear();
    emailController.clear();
    phoneController.clear();
    passwordController.clear();
    setState(() {
      gender = 'Male';
      flutterSelected = true;
      dartSelected = true;
      pythonSelected = false;
      age = 20.0;
      hostelRequired = false;
      transportRequired = false;
      submittedData = null;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Registration'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Text Fields
              const Text('Personal Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              // Name Field
              TextFormField(
                key: const Key('nameField'),
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter student name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Email Field
              TextFormField(
                key: const Key('emailField'),
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter email';
                  }
                  if (!value.contains('@') || !value.contains('.')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Phone Field
              TextFormField(
                key: const Key('phoneField'),
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter phone number';
                  }
                  if (value.trim().length < 10) {
                    return 'Phone number must be at least 10 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Password Field
              TextFormField(
                key: const Key('passwordField'),
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // 2. Gender Selection using Radio buttons
              const Text('Gender', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Radio<String>(
                    key: const Key('genderMale'),
                    value: 'Male',
                    groupValue: gender,
                    onChanged: (val) {
                      setState(() {
                        gender = val!;
                      });
                    },
                  ),
                  const Text('Male'),
                  const SizedBox(width: 20),
                  Radio<String>(
                    key: const Key('genderFemale'),
                    value: 'Female',
                    groupValue: gender,
                    onChanged: (val) {
                      setState(() {
                        gender = val!;
                      });
                    },
                  ),
                  const Text('Female'),
                ],
              ),
              const SizedBox(height: 16),

              // 3. Courses / Skills Selection using Checkbox
              const Text('Courses / Skills', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              CheckboxListTile(
                key: const Key('skillFlutter'),
                title: const Text('Flutter Development'),
                value: flutterSelected,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (bool? val) {
                  setState(() {
                    flutterSelected = val ?? false;
                  });
                },
              ),
              CheckboxListTile(
                key: const Key('skillDart'),
                title: const Text('Dart Programming'),
                value: dartSelected,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (bool? val) {
                  setState(() {
                    dartSelected = val ?? false;
                  });
                },
              ),
              CheckboxListTile(
                key: const Key('skillPython'),
                title: const Text('Python Basics'),
                value: pythonSelected,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (bool? val) {
                  setState(() {
                    pythonSelected = val ?? false;
                  });
                },
              ),
              const SizedBox(height: 16),

              // 4. Age Selection using Slider
              Text('Age: ${age.toInt()} years', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Slider(
                key: const Key('ageSlider'),
                value: age,
                min: 15,
                max: 40,
                divisions: 25,
                label: '${age.toInt()}',
                onChanged: (val) {
                  setState(() {
                    age = val;
                  });
                },
              ),
              const SizedBox(height: 16),

              // 5. Additional Preferences using Switch
              const Text('Additional Preferences', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SwitchListTile(
                key: const Key('hostelSwitch'),
                title: const Text('Need Hostel Accommodation'),
                value: hostelRequired,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) {
                  setState(() {
                    hostelRequired = val;
                  });
                },
              ),
              SwitchListTile(
                key: const Key('transportSwitch'),
                title: const Text('Need Bus Transportation'),
                value: transportRequired,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) {
                  setState(() {
                    transportRequired = val;
                  });
                },
              ),
              const SizedBox(height: 20),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('submitButton'),
                      onPressed: submitForm,
                      child: const Text('Register Student'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('resetButton'),
                      onPressed: resetForm,
                      child: const Text('Reset'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 6. Display Submitted Information Card
              if (submittedData != null)
                Card(
                  key: const Key('submittedCard'),
                  elevation: 4,
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            'SUBMITTED REGISTRATION DETAILS',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
                          ),
                        ),
                        const Divider(),
                        Text('Name: ${submittedData!['name']}'),
                        Text('Email: ${submittedData!['email']}'),
                        Text('Phone: ${submittedData!['phone']}'),
                        Text('Gender: ${submittedData!['gender']}'),
                        Text('Age: ${submittedData!['age']}'),
                        Text('Skills: ${submittedData!['skills']}'),
                        Text('Hostel Required: ${submittedData!['hostel']}'),
                        Text('Transport Required: ${submittedData!['transport']}'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

