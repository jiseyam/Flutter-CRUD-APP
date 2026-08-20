import 'package:flutter/material.dart';

List<Color> avatarColors = [
  Color(0xFF5C6BC0),
  Color(0xFFEC407A),
  Color(0xFF26A69A),
  Color(0xFFFFA726),
  Color(0xFF8D6E63),
  Color(0xFF42A5F5),
  Color(0xFF66BB6A),
  Color(0xFFAB47BC),
];

Color getAvatarColor(String name) {
  if (name.isEmpty) {
    return avatarColors[0];
  }
  int index = name.hashCode.abs() % avatarColors.length;
  return avatarColors[index];
}

String getInitials(String name) {
  List<String> parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) {
    return '?';
  }
  if (parts.length == 1) {
    return parts[0][0].toUpperCase();
  }
  return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
}

class ContactAvatar extends StatelessWidget {
  final String name;
  final double radius;

  ContactAvatar({required this.name, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: getAvatarColor(name),
      child: Text(
        getInitials(name),
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.7,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
