import 'package:flutter_test/flutter_test.dart';

import 'package:assignment/contact_model.dart';

void main() {
  test('Contact round-trips through toMap/fromMap', () {
    Contact contact = Contact(
      id: 1,
      name: 'Alice Smith',
      phone: '01712345678',
      email: 'alice@example.com',
      address: '123, Green Road, Dhaka',
      isFavorite: 1,
    );

    Contact restored = Contact.fromMap(contact.toMap());

    expect(restored.id, contact.id);
    expect(restored.name, contact.name);
    expect(restored.phone, contact.phone);
    expect(restored.email, contact.email);
    expect(restored.address, contact.address);
    expect(restored.isFavorite, contact.isFavorite);
  });

  test('new contact defaults to not favorite', () {
    Contact contact = Contact(name: 'Bob', phone: '1', email: 'b@x.com', address: 'X');

    expect(contact.isFavorite, 0);
  });
}
