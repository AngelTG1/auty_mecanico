import 'package:flutter/material.dart';

class HomeHeaderWidget extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String? profileImage;
  final VoidCallback onLogoutTap;

  const HomeHeaderWidget({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.onLogoutTap,
    this.profileImage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: const Color(0xFFA1A1A1),
          backgroundImage: (profileImage != null && profileImage!.isNotEmpty)
              ? NetworkImage(profileImage!)
              : null,
          child: (profileImage == null || profileImage!.isEmpty)
              ? const Icon(Icons.person, color: Colors.white, size: 20)
              : null,
        ),
        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userName,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                userEmail,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ),

        Row(
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_outlined,
                size: 26,
                color: Colors.black,
              ),
            ),
            IconButton(
              onPressed: onLogoutTap,
              icon: const Icon(
                Icons.logout_rounded,
                size: 26,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
