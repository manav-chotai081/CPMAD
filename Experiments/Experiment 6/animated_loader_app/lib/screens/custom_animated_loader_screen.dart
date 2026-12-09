import 'package:flutter/material.dart';
import 'package:animated_loader_app/screens/custom_animated_loader_screen.dart';

class CustomAnimatedLoaderScreen extends StatefulWidget {
  const CustomAnimatedLoaderScreen({super.key});

  @override
  State<CustomAnimatedLoaderScreen> createState() => _CustomAnimatedLoaderScreenState();
}

class _CustomAnimatedLoaderScreenState extends State<CustomAnimatedLoaderScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  late Animation<double> _pulseAnimation;
  bool isContentLoading = true;

  @override
  void initState() {
    super.initState();
    // Rotation animation controller
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeInOut),
    );

    // Start repeating if loading
    if (isContentLoading) {
      _rotationController.repeat();
    }
  }

  void _toggleLoading() {
    setState(() {
      isContentLoading = !isContentLoading;
      if (isContentLoading) {
        _rotationController.repeat();
      } else {
        _rotationController.stop(); // Stop ticker so pumpAndSettle can settle
      }
    });
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Custom Animated Loader'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isContentLoading) ...[
                // Custom Built Loader using RotationTransition and ScaleTransition
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: RotationTransition(
                    turns: _rotationController,
                    child: Container(
                      key: const Key('customLoaderWidget'),
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        gradient: SweepGradient(
                          colors: [
                            Colors.teal,
                            Colors.cyan,
                            Colors.blue,
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.4, 0.7, 1.0],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(Icons.sync, color: Colors.teal, size: 28),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Loading student records...',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.teal),
                ),
              ] else ...[
                Card(
                  key: const Key('loadedContentCard'),
                  color: Colors.green.shade50,
                  elevation: 3,
                  child: const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 60),
                        SizedBox(height: 12),
                        Text(
                          'Data Loaded Successfully!',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                        SizedBox(height: 6),
                        Text('All resources have been fetched without errors.'),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 40),
              ElevatedButton(
                key: const Key('toggleLoaderButton'),
                onPressed: _toggleLoading,
                child: Text(isContentLoading ? 'Show Completed State' : 'Restart Loading'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
