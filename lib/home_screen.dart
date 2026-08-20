import 'package:flutter/material.dart';
import 'main.dart';
import 'contact_model.dart';
import 'database_helper.dart';
import 'contact_avatar.dart';
import 'add_edit_contact_screen.dart';
import 'contact_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Contact> allContacts = [];
  bool isLoading = true;
  bool favoritesOnly = false;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  Future loadContacts() async {
    setState(() {
      isLoading = true;
    });
    List<Contact> contacts = await DatabaseHelper.instance.readAllContacts();
    setState(() {
      allContacts = contacts;
      isLoading = false;
    });
  }

  List<Contact> getVisibleContacts() {
    List<Contact> contacts = allContacts;

    if (favoritesOnly) {
      contacts = contacts.where((c) => c.isFavorite == 1).toList();
    }

    String query = searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      contacts = contacts.where((c) => c.name.toLowerCase().contains(query)).toList();
    }

    return contacts;
  }

  Future toggleFavorite(Contact contact) async {
    contact.isFavorite = contact.isFavorite == 1 ? 0 : 1;
    await DatabaseHelper.instance.update(contact);
    loadContacts();
  }

  Future openAddContact() async {
    bool? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditContactScreen()),
    );
    if (result == true) {
      loadContacts();
    }
  }

  Future openDetail(Contact contact) async {
    bool? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ContactDetailScreen(contact: contact)),
    );
    if (result == true) {
      loadContacts();
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Contact> contacts = getVisibleContacts();

    return Scaffold(
      appBar: AppBar(
        title: Text(favoritesOnly ? 'Favorites' : 'My Contacts'),
        actions: [
          IconButton(
            icon: Icon(favoritesOnly ? Icons.star : Icons.star_border),
            onPressed: () {
              setState(() {
                favoritesOnly = !favoritesOnly;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: primaryPurple,
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Search contacts by name',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : contacts.isEmpty
                    ? buildEmptyState()
                    : ListView.separated(
                        padding: EdgeInsets.only(bottom: 88),
                        itemCount: contacts.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          indent: 84,
                          color: Colors.grey.shade200,
                        ),
                        itemBuilder: (context, index) {
                          Contact contact = contacts[index];
                          return ListTile(
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            leading: ContactAvatar(name: contact.name),
                            title: Text(
                              contact.name,
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(contact.phone),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    contact.isFavorite == 1 ? Icons.star : Icons.star_border,
                                    color: contact.isFavorite == 1 ? Colors.amber : Colors.grey,
                                  ),
                                  onPressed: () => toggleFavorite(contact),
                                ),
                                Icon(Icons.chevron_right, color: Colors.grey),
                              ],
                            ),
                            onTap: () => openDetail(contact),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddContact,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget buildEmptyState() {
    String title;
    String subtitle;
    IconData icon;

    if (searchController.text.trim().isNotEmpty) {
      title = 'No matching contacts';
      subtitle = 'Try a different name.';
      icon = Icons.search_off;
    } else if (favoritesOnly) {
      title = 'No favorites yet';
      subtitle = 'Tap the star on a contact to add it here.';
      icon = Icons.star_border;
    } else {
      title = 'No contacts yet';
      subtitle = 'Add your first contact by tapping the + button below.';
      icon = Icons.contacts_outlined;
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: primaryPurple.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: primaryPurple.withOpacity(0.6)),
            ),
            SizedBox(height: 20),
            Text(
              title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
