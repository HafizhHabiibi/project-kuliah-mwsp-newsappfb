import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/users_service.dart';
import 'login_page.dart';
import 'edit_profile_page.dart';
import 'home_page.dart'; // ← TAMBAHKAN INI

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Kalau belum login → redirect ke login
    if (user == null) {
      Future.microtask(() {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),

        // ➤ TOMBOL BACK KE News
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              // ➤ SETELAH LOGOUT → KE News
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const NewsHomePage()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: StreamBuilder(
        stream: UserService().getUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.data() == null) {
            return const Center(child: Text("Profile data not found."));
          }

          final data = snapshot.data!.data()!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // FOTO PROFIL
                CircleAvatar(
                  radius: 60,
                  backgroundImage:
                      (data['photoUrl'] != null &&
                          data['photoUrl'].toString().isNotEmpty)
                      ? NetworkImage(data['photoUrl'])
                      : const AssetImage("assets/default_profile.png")
                            as ImageProvider,
                ),

                const SizedBox(height: 20),

                // USERNAME
                Text(
                  (data['username'] ?? "").isEmpty
                      ? "No username"
                      : data['username'],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                // EMAIL
                Text(
                  user.email ?? "",
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 15),

                // BIO
                Text(
                  (data['bio'] ?? "").isEmpty ? "No bio yet..." : data['bio'],
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                // BUTTON EDIT PROFILE
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProfilePage(data: data),
                        ),
                      );
                    },
                    child: const Text("Edit Profile"),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
