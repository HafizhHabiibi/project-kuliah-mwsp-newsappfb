import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/dummy_data.dart';
import '../widgets/news_card.dart';
import '../widgets/category_selector.dart';
import '../pages/details_page.dart';
import '../pages/login_page.dart';
import '../pages/profile_page.dart';
import '../pages/bookmark_page.dart';

class NewsHomePage extends StatefulWidget {
  const NewsHomePage({super.key});

  @override
  State<NewsHomePage> createState() => _NewsHomePageState();
}

class _NewsHomePageState extends State<NewsHomePage> {
  bool isGridView = false;
  String? selectedCategory;
  String searchQuery = "";

  int _currentIndex = 0;

  void _openProtectedPage(Widget page) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final filteredNews = dummyNews.where((n) {
      final matchesCategory = selectedCategory == null
          ? true
          : n["category"] == selectedCategory;

      final matchesSearch = n["title"]!.toLowerCase().contains(
        searchQuery.toLowerCase(),
      );

      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: !isGridView
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: const Text(
                "NewsFeed",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                Builder(
                  builder: (context) {
                    final user = FirebaseAuth.instance.currentUser;

                    // Jika belum login → tampilkan icon notifikasi
                    if (user == null) {
                      return IconButton(
                        icon: const Icon(
                          Icons.notifications_none,
                          color: Colors.black,
                        ),
                        onPressed: () {},
                      );
                    }

                    // Jika sudah login → tampilkan foto profil + username
                    final photoUrl = user.photoURL;
                    final displayName =
                        user.displayName ?? user.email!.split('@')[0];

                    return Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(50),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfilePage(),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.grey.shade300,
                              backgroundImage:
                                  (photoUrl != null && photoUrl.isNotEmpty)
                                  ? NetworkImage(photoUrl)
                                  : null,
                              child: (photoUrl == null || photoUrl.isEmpty)
                                  ? Text(
                                      displayName[0].toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              displayName,
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            )
          : null,

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isGridView)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => setState(() => isGridView = false),
                    ),
                    Expanded(
                      child: TextField(
                        onChanged: (val) => setState(() => searchQuery = val),
                        decoration: InputDecoration(
                          hintText: "Search news...",
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: const Color(0xFFF4F4F4),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.tune, color: Colors.black),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

            if (!isGridView)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Category News",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => isGridView = true),
                      child: const Text(
                        "View All",
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CategorySelector(
                selectedCategory: selectedCategory ?? "",
                onCategorySelected: (category) {
                  setState(() {
                    if (selectedCategory == category) {
                      selectedCategory = null;
                    } else {
                      selectedCategory = category;
                    }
                  });
                },
                excludeAll: true,
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: isGridView
                    ? buildGridView(filteredNews)
                    : buildListView(filteredNews),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        currentIndex: _currentIndex,

        onTap: (index) {
          if (index == 0 || index == 1) {
            setState(() => _currentIndex = index);
          }

          if (index == 2) {
            _openProtectedPage(const BookmarkPage());
          }

          if (index == 3) {
            _openProtectedPage(const ProfilePage());
          }
        },

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: ''),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_collection_rounded),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border_rounded),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: '',
          ),
        ],
      ),
    );
  }

  Widget buildGridView(List<Map<String, String>> newsList) {
    return GridView.builder(
      itemCount: newsList.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final news = newsList[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NewsDetailPage(news: news)),
            );
          },
          child: NewsCard(news: news, isGrid: true),
        );
      },
    );
  }

  Widget buildListView(List<Map<String, String>> newsList) {
    return ListView.builder(
      itemCount: newsList.length,
      itemBuilder: (context, index) {
        final news = newsList[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NewsDetailPage(news: news)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: NewsCard(news: news, isGrid: false),
          ),
        );
      },
    );
  }
}
