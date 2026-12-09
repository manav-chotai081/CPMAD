import 'package:flutter/material.dart';
import 'package:developer_portfolio/widgets/portfolio_widgets.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer Portfolio'),
        centerTitle: true,
        elevation: 2,
      ),
      // SafeArea ensures UI does not overlap device notches or status bar
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card with Profile Picture & Basic Info
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
                  child: Column(
                    children: [
                      // Profile Picture avatar using Container with border and Icon/Image
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.indigo.shade100,
                          border: Border.all(color: Colors.indigo, width: 3),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 65,
                          color: Colors.indigo,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Developer Name
                      const Text(
                        'Manav Chotai',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Title / Role
                      const Text(
                        'Flutter & Mobile App Developer',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.indigo,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Qualification
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.school, size: 18, color: Colors.grey),
                          SizedBox(width: 6),
                          Text(
                            'B.Tech in Information & Communication Technology',
                            style: TextStyle(fontSize: 13, color: Colors.black54),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Responsive Stats Section using Row, Expanded and Flexible
              Row(
                children: [
                  Expanded(
                    child: Card(
                      color: Colors.indigo.shade50,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Column(
                          children: [
                            Text(
                              '10+',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
                            ),
                            SizedBox(height: 2),
                            Text('Projects', style: TextStyle(fontSize: 13, color: Colors.black54)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Card(
                      color: Colors.indigo.shade50,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Column(
                          children: [
                            Text(
                              '5th Sem',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
                            ),
                            SizedBox(height: 2),
                            Text('Semester', style: TextStyle(fontSize: 13, color: Colors.black54)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 1,
                    child: Card(
                      color: Colors.indigo.shade50,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Column(
                          children: [
                            Text(
                              '9.0+',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
                            ),
                            SizedBox(height: 2),
                            Text('CPI / Grade', style: TextStyle(fontSize: 13, color: Colors.black54)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // About Section inside a Card
              const Card(
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.indigo, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'About Me',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Divider(),
                      Text(
                        'Passionate software engineering student focused on creating cross-platform mobile applications using Flutter and Dart. Experienced with clean UI design, responsive widgets, and asynchronous app development.',
                        style: TextStyle(fontSize: 14, height: 1.4, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Technical Skills Section using Reusable SkillItem widget
              const Text(
                'Technical Skills',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  SkillItem(skillName: 'Flutter', icon: Icons.flutter_dash),
                  SkillItem(skillName: 'Dart', icon: Icons.code),
                  SkillItem(skillName: 'Mobile UI/UX', icon: Icons.phone_android),
                  SkillItem(skillName: 'Git & GitHub', icon: Icons.merge_type),
                  SkillItem(skillName: 'REST APIs', icon: Icons.cloud_sync),
                  SkillItem(skillName: 'Firebase', icon: Icons.storage),
                ],
              ),

              const SizedBox(height: 24),

              // Contact Information Section using Reusable ContactItem widget
              const Text(
                'Contact Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const ContactItem(
                icon: Icons.email,
                label: 'Email',
                value: 'manav.chotai@example.com',
              ),
              const ContactItem(
                icon: Icons.phone,
                label: 'Phone',
                value: '+91 98765 43210',
              ),
              const ContactItem(
                icon: Icons.location_on,
                label: 'Location',
                value: 'Gujarat, India',
              ),
              const ContactItem(
                icon: Icons.link,
                label: 'GitHub',
                value: 'github.com/manavchotai',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

