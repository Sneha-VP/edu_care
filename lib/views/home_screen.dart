import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/home_controller.dart';
import '../core/widgets.dart';
import '../models/feed.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late HomeController ctrl;

  @override
  void initState() {
    super.initState();
    ctrl = context.read<HomeController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ctrl.fetchCategories();
      ctrl.fetchFeeds();
    });
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeController>();

    return Scaffold(
      backgroundColor: Colors.black,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: () => Navigator.pushNamed(context, '/add_feed'),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: home.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await home.fetchFeeds();
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SizedBox(
                    height: 20,
                  ),
                  // Greeting + Profile
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text("Hello Maria",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(
                            height: 10,
                          ),
                          Text("Welcome back to Section",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              )),
                        ],
                      ),
                      const Spacer(),
                      CircleAvatar(
                        backgroundImage: NetworkImage(
                          "https://i.pravatar.cc/150?img=5", // replace with user profile
                        ),
                        radius: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // Category filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildChip("Explore", isActive: true),
                        _buildChip("Trending"),
                        _buildChip("All Categories"),
                        ...home.categories
                            .map((c) => _buildChip(c.name))
                            .toList(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Feeds
                  ...home.feeds.map((f) {
                    final play = home.currentlyPlayingFeedId == f.id;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade900,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // User header
                          ListTile(
                            leading: const CircleAvatar(
                              backgroundImage: NetworkImage(
                                "https://i.pravatar.cc/150?img=8", // replace with feed.userImage
                              ),
                            ),
                            title: Text(
                              "Unknown",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            subtitle: const Text("5 days ago",
                                style: TextStyle(color: Colors.grey)),
                          ),

                          // Video player widget
                          FeedVideoWidget(
                            feed: f,
                            play: play,
                            onPlay: () {
                              home.setCurrentlyPlaying(play ? null : f.id);
                            },
                          ),

                          // Description
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Text(
                              f.desc,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildChip(String text, {bool isActive = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? Color(0xFF171717) : Colors.transparent,
        border: isActive
            ? Border.all(color: Colors.red)
            : Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
