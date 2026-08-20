import 'package:flutter/material.dart';
import 'contact_model.dart';
import 'database_helper.dart';
import 'contact_avatar.dart';
import 'add_edit_contact_screen.dart';

class ContactDetailScreen extends StatefulWidget {
  final Contact contact;

  ContactDetailScreen({required this.contact});

  @override
  _ContactDetailScreenState createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  late Contact contact;

  @override
  void initState() {
    super.initState();
    contact = widget.contact;
  }

  Future toggleFavorite() async {
    setState(() {
      contact.isFavorite = contact.isFavorite == 1 ? 0 : 1;
    });
    await DatabaseHelper.instance.update(contact);
  }

  Future editContact() async {
    bool? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditContactScreen(contact: contact)),
    );
    if (result == true) {
      Navigator.pop(context, true);
    }
  }

  Future confirmDelete() async {
    bool? confirmed = await showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Color(0xFFFCE4EC),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.delete_outline, color: Colors.redAccent, size: 32),
              ),
              SizedBox(height: 16),
              Text(
                'Delete Contact',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Are you sure you want to delete ${contact.name}?',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Cancel'),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.delete(contact.id!);
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Contact Details'),
        actions: [
          IconButton(
            icon: Icon(contact.isFavorite == 1 ? Icons.star : Icons.star_border),
            onPressed: toggleFavorite,
          ),
          IconButton(icon: Icon(Icons.edit_outlined), onPressed: editContact),
          IconButton(icon: Icon(Icons.delete_outline), onPressed: confirmDelete),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Center(child: ContactAvatar(name: contact.name, radius: 48)),
          SizedBox(height: 16),
          Center(
            child: Text(
              contact.name,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 24),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.phone_outlined),
                  title: Text(contact.phone),
                  subtitle: Text('Mobile'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.email_outlined),
                  title: Text(contact.email),
                  subtitle: Text('Email'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.location_on_outlined),
                  title: Text(contact.address),
                  subtitle: Text('Address'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
