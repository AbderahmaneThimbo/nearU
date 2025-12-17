import 'package:flutter/material.dart';

class UserCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final VoidCallback? onTap;
  const UserCard({super.key, required this.title, this.subtitle, this.imageUrl, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null, child: imageUrl == null ? const Icon(Icons.person) : null),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
