import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/users_service.dart';
import 'login_page.dart';
import 'edit_profile_page.dart';
import 'home_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> dummyPhotos = List.generate(
    12,
    (i) => "https://picsum.photos/seed/pic$i/400",
  );

  final List<String> dummyVideos = List.generate(
    12,
    (i) => "https://picsum.photos/seed/video$i/400",
  );

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Tetap logika asli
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
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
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
          if (!snapshot.hasData || snapshot.data!.data() == null) {
            return const Center(child: Text("Profile data not found."));
          }

          final data = snapshot.data!.data()!;

          return Column(
            children: [
              const SizedBox(height: 16),

              Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: (data['photoUrl'] ?? "").isNotEmpty
                        ? NetworkImage(data['photoUrl'])
                        : const AssetImage("assets/default_profile.png")
                              as ImageProvider,
                  ),
                  const SizedBox(height: 12),

                  Text(
                    (data['username'] ?? "").isEmpty
                        ? "No username"
                        : data['username'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    user.email ?? "",
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),

                  const SizedBox(height: 10),

                  // BIO
                  Text(
                    (data['bio'] ?? "").isEmpty ? "No bio yet..." : data['bio'],
                    style: const TextStyle(fontSize: 15),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  // FOLLOWERS & FOLLOWING (dummy)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCountColumn("Following", 120),
                      const SizedBox(width: 35),
                      _buildCountColumn("Followers", 3200),
                      const SizedBox(width: 35),
                      _buildCountColumn("Likes", 82000),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // EDIT PROFILE BUTTON
                  SizedBox(
                    width: 130,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfilePage(data: data),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Edit Profile"),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Divider(),

              TabBar(
                controller: _tabController,
                indicatorColor: Colors.black,
                labelColor: Colors.black,
                unselectedLabelColor: Colors.grey,
                tabs: const [
                  Tab(icon: Icon(Icons.grid_on)),
                  Tab(icon: Icon(Icons.video_library)),
                ],
              ),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPhotoGrid(dummyPhotos),
                    _buildVideoGrid(dummyVideos),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // WIDGET COUNTER
  Widget _buildCountColumn(String title, int value) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        Text(title, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      ],
    );
  }

  // GRID FOTO
  Widget _buildPhotoGrid(List<String> images) {
    return GridView.builder(
      padding: const EdgeInsets.all(4),
      itemCount: images.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemBuilder: (_, index) {
        return Image.network(images[index], fit: BoxFit.cover);
      },
    );
  }

  // GRID VIDEO
  Widget _buildVideoGrid(List<String> images) {
    return GridView.builder(
      padding: const EdgeInsets.all(4),
      itemCount: images.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemBuilder: (_, index) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.network(images[index], fit: BoxFit.cover),
            Container(color: Colors.black.withOpacity(0.3)),
            const Center(
              child: Icon(
                Icons.play_circle_fill_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
          ],
        );
      },
    );
  }
}
