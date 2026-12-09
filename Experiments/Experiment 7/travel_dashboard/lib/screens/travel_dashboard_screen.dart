import 'package:flutter/material.dart';

class TravelDashboardScreen extends StatelessWidget {
  const TravelDashboardScreen({super.key});

  final List<Map<String, dynamic>> categories = const [
    {'name': 'Mountains', 'icon': Icons.terrain, 'color': Colors.teal},
    {'name': 'Beaches', 'icon': Icons.beach_access, 'color': Colors.blue},
    {'name': 'Historical', 'icon': Icons.account_balance, 'color': Colors.amber},
    {'name': 'Forests', 'icon': Icons.park, 'color': Colors.green},
  ];

  final List<Map<String, String>> destinations = const [
    {
      'name': 'Manali, Himachal Pradesh',
      'category': 'Mountains',
      'rating': '4.8 ★',
      'cost': 'Rs. 12,000 / person',
    },
    {
      'name': 'Goa Coastal Paradise',
      'category': 'Beaches',
      'rating': '4.7 ★',
      'cost': 'Rs. 9,500 / person',
    },
    {
      'name': 'Jaipur Royal Palaces',
      'category': 'Historical',
      'rating': '4.9 ★',
      'cost': 'Rs. 8,000 / person',
    },
    {
      'name': 'Gir National Park',
      'category': 'Forests',
      'rating': '4.6 ★',
      'cost': 'Rs. 7,500 / person',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 1. Collapsing Travel Header
          SliverAppBar(
            expandedHeight: 220.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Explore Destinations',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.teal, Colors.cyan],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.flight_takeoff, size: 80, color: Colors.white24),
                ),
              ),
            ),
          ),

          // 2. Featured Destination Banner using Stack
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Featured Spotlight', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Card(
                    key: const Key('featuredTravelCard'),
                    elevation: 4,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Stack(
                      children: [
                        Container(
                          height: 160,
                          color: Colors.teal.shade900,
                          child: const Center(
                            child: Icon(Icons.landscape, size: 90, color: Colors.white24),
                          ),
                        ),
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.transparent, Colors.black.withAlpha(210)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.teal,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('TRENDING', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const Positioned(
                          bottom: 12,
                          left: 12,
                          right: 12,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Leh-Ladakh Scenic Expedition',
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              Text('High altitude passes, crystal lakes & monasteries', style: TextStyle(color: Colors.white70, fontSize: 13)),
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

          // 3. Category Heading
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
              child: Text('Travel Themes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),

          // 4. Categories Grid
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
                    color: (cat['color'] as Color).withAlpha(25),
                    elevation: 1,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(cat['icon'] as IconData, color: cat['color'] as Color),
                          const SizedBox(width: 8),
                          Text(
                            cat['name'] as String,
                            style: TextStyle(fontWeight: FontWeight.bold, color: cat['color'] as Color),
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

          // 5. Popular Packages Header
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              child: Text('Popular Packages', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),

          // 6. Destination List using SliverList
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final dest = destinations[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.teal.shade100,
                      child: const Icon(Icons.place, color: Colors.teal),
                    ),
                    title: Text(dest['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${dest['category']} • ${dest['cost']}'),
                    trailing: Text(
                      dest['rating']!,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                  ),
                );
              },
              childCount: destinations.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

