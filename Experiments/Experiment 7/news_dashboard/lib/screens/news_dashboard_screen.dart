import 'package:flutter/material.dart';

class NewsArticle {
  final String title;
  final String category;
  final String time;
  final IconData icon;

  const NewsArticle({
    required this.title,
    required this.category,
    required this.time,
    required this.icon,
  });
}

class NewsCategory {
  final String name;
  final IconData icon;
  final Color color;

  const NewsCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}

class NewsDashboardScreen extends StatefulWidget {
  const NewsDashboardScreen({super.key});

  @override
  State<NewsDashboardScreen> createState() => _NewsDashboardScreenState();
}

class _NewsDashboardScreenState extends State<NewsDashboardScreen> {
  // Sample Categories
  final List<NewsCategory> categories = const [
    NewsCategory(name: 'Tech', icon: Icons.computer, color: Colors.blue),
    NewsCategory(name: 'Business', icon: Icons.trending_up, color: Colors.green),
    NewsCategory(name: 'Sports', icon: Icons.sports_cricket, color: Colors.orange),
    NewsCategory(name: 'Science', icon: Icons.science, color: Colors.purple),
  ];

  // Sample News Articles
  List<NewsArticle> articles = [
    const NewsArticle(
      title: 'Flutter 3.x Revolutionizes Cross-Platform Performance',
      category: 'Tech',
      time: '10 mins ago',
      icon: Icons.flutter_dash,
    ),
    const NewsArticle(
      title: 'Global Tech Giants Announce Breakthrough in AI & Quantum Computing',
      category: 'Tech',
      time: '35 mins ago',
      icon: Icons.memory,
    ),
    const NewsArticle(
      title: 'Stock Markets Hit Record Highs Amidst Positive Economic Outlook',
      category: 'Business',
      time: '1 hour ago',
      icon: Icons.account_balance,
    ),
    const NewsArticle(
      title: 'Championship Finals: Thrilling Match Ends in Historic Victory',
      category: 'Sports',
      time: '2 hours ago',
      icon: Icons.emoji_events,
    ),
    const NewsArticle(
      title: 'Space Agency Successfully Launches Next-Gen Climate Satellite',
      category: 'Science',
      time: '3 hours ago',
      icon: Icons.rocket_launch,
    ),
  ];

  // Refresh indicator simulation
  Future<void> _refreshNews() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      // Simulate new updated article at top
      articles.insert(
        0,
        const NewsArticle(
          title: 'Breaking: Major Green Energy Innovation Announced Today',
          category: 'Science',
          time: 'Just now',
          icon: Icons.eco,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Pull-to-refresh behavior using RefreshIndicator
      body: RefreshIndicator(
        onRefresh: _refreshNews,
        child: CustomScrollView(
          slivers: [
            // 1. Collapsing SliverAppBar with Header
            SliverAppBar(
              expandedHeight: 200.0,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'News Dashboard',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.indigo, Colors.blueAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.newspaper, size: 70, color: Colors.white24),
                  ),
                ),
              ),
            ),

            // 2. Featured Article Section using Stack & Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Featured Story',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      key: const Key('featuredArticleCard'),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          // Background Banner Container
                          Container(
                            height: 150,
                            color: Colors.indigo.shade900,
                            child: const Center(
                              child: Icon(Icons.public, size: 80, color: Colors.white24),
                            ),
                          ),
                          // Dark gradient overlay for text readability
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.transparent, Colors.black.withAlpha(200)],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ),
                          // Top Category Badge
                          Positioned(
                            top: 10,
                            left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'FEATURED',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                          ),
                          // Headline & Timestamp
                          const Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Global Summit 2026: Sustainable Future & Technology',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Updated 15 mins ago • World News',
                                  style: TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Section Title for Categories
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                child: Text(
                  'Explore Categories',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // 4. Category Grid using SliverGrid
            SliverPadding(
              padding: const EdgeInsets.all(12.0),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.2,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final cat = categories[index];
                    return Card(
                      color: cat.color.withAlpha(25),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: cat.color.withAlpha(100)),
                      ),
                      child: InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Selected category: ${cat.name}')),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(cat.icon, color: cat.color, size: 26),
                            const SizedBox(width: 8),
                            Text(
                              cat.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: cat.color,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: categories.length,
                ),
              ),
            ),

            // 5. Section Title for Latest Articles
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Text(
                  'Latest News Feed',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // 6. News Feed using SliverList & ListTile
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final article = articles[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo.shade50,
                        child: Icon(article.icon, color: Colors.indigo),
                      ),
                      title: Text(
                        article.title,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      subtitle: Text('${article.category} • ${article.time}'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Reading: ${article.title}')),
                        );
                      },
                    ),
                  );
                },
                childCount: articles.length,
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 20),
            ),
          ],
        ),
      ),
    );
  }
}

