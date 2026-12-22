import 'package:flutter/material.dart';
import '../widgets/app_footer.dart';

class NotFoundPage extends StatelessWidget {
  final String? routeName;

  const NotFoundPage({super.key, this.routeName});

  static const Color navyBlue = Color(0xFF0B1F45);
  static const Color electricBlue = Color(0xFF1677E8);

  @override
  Widget build(BuildContext context) {
    final cleanedPath = (routeName ?? '').trim();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        title: const Text('404 - Page Not Found'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 64,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: electricBlue.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.find_in_page_outlined,
                          size: 64,
                          color: navyBlue,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        '404',
                        style: TextStyle(
                          color: electricBlue,
                          fontSize: 56,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Page / File Not Found',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: navyBlue,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        cleanedPath.isNotEmpty
                            ? 'The requested path "$cleanedPath" could not be found.'
                            : 'The page or file you requested could not be found.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: navyBlue.withValues(alpha: 0.72),
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: navyBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                            ),
                            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/',
                              (r) => false,
                            ),
                            icon: const Icon(Icons.home_outlined),
                            label: const Text('Go to Home'),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: navyBlue,
                              side: const BorderSide(color: navyBlue),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                            ),
                            onPressed: () => Navigator.pushReplacementNamed(
                              context,
                              '/products',
                            ),
                            icon: const Icon(Icons.inventory_2_outlined),
                            label: const Text('Browse Products'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const AppFooter(),
          ],
        ),
      ),
    );
  }
}

