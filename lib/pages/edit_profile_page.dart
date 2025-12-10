import 'package:flutter/material.dart';
import '../services/users_service.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> data;

  const EditProfilePage({super.key, required this.data});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final UserService _userService = UserService();

  late TextEditingController _usernameC;
  late TextEditingController _bioC;
  late TextEditingController _photoUrlC;

  @override
  void initState() {
    super.initState();

    _usernameC = TextEditingController(text: widget.data['username']);
    _bioC = TextEditingController(text: widget.data['bio']);
    _photoUrlC = TextEditingController(text: widget.data['photoUrl']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // FOTO REALTIME PREVIEW
            CircleAvatar(
              radius: 60,
              backgroundImage: (_photoUrlC.text.isNotEmpty)
                  ? NetworkImage(_photoUrlC.text)
                  : const AssetImage("assets/default_profile.png")
                        as ImageProvider,
              onBackgroundImageError: (_, __) {},
            ),

            const SizedBox(height: 20),

            // PHOTO URL INPUT
            TextField(
              controller: _photoUrlC,
              decoration: const InputDecoration(
                labelText: "Photo URL",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),

            const SizedBox(height: 15),

            // USERNAME
            TextField(
              controller: _usernameC,
              decoration: const InputDecoration(
                labelText: "Username",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // BIO
            TextField(
              controller: _bioC,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Bio",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await _userService.updateProfile(
                    username: _usernameC.text.trim(),
                    bio: _bioC.text.trim(),
                    photoUrl: _photoUrlC.text.trim(),
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Profile updated!")),
                  );

                  Navigator.pop(context);
                },
                child: const Text("Save Changes"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
