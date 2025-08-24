import 'package:flutter/material.dart';

class CustomListTile extends StatelessWidget {
  final String title;
  final bool showLeadingIcon;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final VoidCallback onTap;

  const CustomListTile({
    super.key,
    required this.title,
    this.showLeadingIcon = false,
    this.leadingIcon,
    this.trailingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: showLeadingIcon ? leadingIcon : null,
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
      ),
      trailing: trailingIcon,
      onTap: onTap,
    );
  }
}