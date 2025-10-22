import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = '';
  String phone = '';
  String email = '';
  String gender = 'Male';
  List<String> emergencyContacts = [];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _emergencyController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile & Emergency Contacts'),
        backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Personal Information
            Card(
              elevation: 3,
              color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.green : Colors.green,
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        labelStyle: TextStyle(color: isDarkMode ? Colors.grey[400] : null),
                        prefixIcon: Icon(Icons.person, color: Colors.green),
                        border: OutlineInputBorder(),
                        filled: isDarkMode,
                        fillColor: isDarkMode ? Color(0xFF2D2D2D) : null,
                      ),
                      style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        labelStyle: TextStyle(color: isDarkMode ? Colors.grey[400] : null),
                        prefixIcon: Icon(Icons.phone, color: Colors.green),
                        border: OutlineInputBorder(),
                        filled: isDarkMode,
                        fillColor: isDarkMode ? Color(0xFF2D2D2D) : null,
                      ),
                      keyboardType: TextInputType.phone,
                      style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email (for updates)',
                        labelStyle: TextStyle(color: isDarkMode ? Colors.grey[400] : null),
                        prefixIcon: Icon(Icons.email, color: Colors.green),
                        border: OutlineInputBorder(),
                        filled: isDarkMode,
                        fillColor: isDarkMode ? Color(0xFF2D2D2D) : null,
                      ),
                      keyboardType: TextInputType.emailAddress,
                      style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                    ),
                    SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: gender,
                      decoration: InputDecoration(
                        labelText: 'Gender',
                        labelStyle: TextStyle(color: isDarkMode ? Colors.grey[400] : null),
                        prefixIcon: Icon(Icons.person_outline, color: Colors.green),
                        border: OutlineInputBorder(),
                        filled: isDarkMode,
                        fillColor: isDarkMode ? Color(0xFF2D2D2D) : null,
                      ),
                      dropdownColor: isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
                      style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                      items: ['Male', 'Female', 'Other']
                          .map((gender) => DropdownMenuItem(
                                value: gender,
                                child: Text(gender, style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          gender = value!;
                        });
                      },
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      child: Text('Save Profile'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 20),
            
            // Emergency Contacts
            Card(
              elevation: 3,
              color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency Contacts',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Add trusted contacts for emergency situations',
                      style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _emergencyController,
                            decoration: InputDecoration(
                              labelText: 'Emergency Contact Number',
                              labelStyle: TextStyle(color: isDarkMode ? Colors.grey[400] : null),
                              prefixIcon: Icon(Icons.contact_emergency, color: Colors.red),
                              border: OutlineInputBorder(),
                              filled: isDarkMode,
                              fillColor: isDarkMode ? Color(0xFF2D2D2D) : null,
                            ),
                            keyboardType: TextInputType.phone,
                            style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                          ),
                        ),
                        SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _addEmergencyContact,
                          child: Icon(Icons.add),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    ...emergencyContacts.map((contact) => ListTile(
                          leading: Icon(Icons.contact_phone, color: Colors.red),
                          title: Text(contact, style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeEmergencyContact(contact),
                          ),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProfile() {
    setState(() {
      name = _nameController.text;
      phone = _phoneController.text;
      email = _emailController.text;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _addEmergencyContact() {
    if (_emergencyController.text.isNotEmpty) {
      setState(() {
        emergencyContacts.add(_emergencyController.text);
        _emergencyController.clear();
      });
    }
  }

  void _removeEmergencyContact(String contact) {
    setState(() {
      emergencyContacts.remove(contact);
    });
  }
}