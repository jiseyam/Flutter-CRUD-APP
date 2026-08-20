import 'package:flutter/material.dart';
import 'main.dart';
import 'contact_model.dart';
import 'database_helper.dart';

class AddEditContactScreen extends StatefulWidget {
  final Contact? contact;

  AddEditContactScreen({this.contact});

  @override
  _AddEditContactScreenState createState() => _AddEditContactScreenState();
}

class _AddEditContactScreenState extends State<AddEditContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late String name;
  late String phone;
  late String email;
  late String address;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    name = widget.contact?.name ?? '';
    phone = widget.contact?.phone ?? '';
    email = widget.contact?.email ?? '';
    address = widget.contact?.address ?? '';
  }

  Future saveContact() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();

    setState(() {
      isSaving = true;
    });

    Contact contact = Contact(
      id: widget.contact?.id,
      name: name,
      phone: phone,
      email: email,
      address: address,
      isFavorite: widget.contact?.isFavorite ?? 0,
    );

    if (widget.contact == null) {
      await DatabaseHelper.instance.create(contact);
    } else {
      await DatabaseHelper.instance.update(contact);
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.contact != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Contact' : 'Add Contact'),
        actions: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: isSaving ? null : saveContact,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: primaryPurple.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.camera_alt_outlined, size: 32, color: primaryPurple),
              ),
            ),
            SizedBox(height: 28),
            TextFormField(
              initialValue: name,
              decoration: InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              onSaved: (value) => name = value ?? '',
              validator: (value) => value!.isEmpty ? 'Please enter a name' : null,
            ),
            SizedBox(height: 16),
            TextFormField(
              initialValue: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              onSaved: (value) => phone = value ?? '',
              validator: (value) => value!.isEmpty ? 'Please enter a phone number' : null,
            ),
            SizedBox(height: 16),
            TextFormField(
              initialValue: email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              onSaved: (value) => email = value ?? '',
              validator: (value) => value!.isEmpty ? 'Please enter an email' : null,
            ),
            SizedBox(height: 16),
            TextFormField(
              initialValue: address,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              onSaved: (value) => address = value ?? '',
              validator: (value) => value!.isEmpty ? 'Please enter an address' : null,
            ),
            SizedBox(height: 32),
            ElevatedButton(
              onPressed: isSaving ? null : saveContact,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(isEditing ? 'Update Contact' : 'Save Contact'),
            ),
          ],
        ),
      ),
    );
  }
}
