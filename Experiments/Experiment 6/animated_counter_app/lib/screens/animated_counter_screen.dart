import 'package:flutter/material.dart';

class AnimatedCounterScreen extends StatefulWidget {
  const AnimatedCounterScreen({super.key});

  @override
  State<AnimatedCounterScreen> createState() => _AnimatedCounterScreenState();
}

class _AnimatedCounterScreenState extends State<AnimatedCounterScreen>
    with SingleTickerProviderStateMixin {
  int counter = 0;

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    // AnimationController with 300ms duration
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // Scale animation using Curves.elasticOut
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    // Subtle rotation animation (-0.05 to +0.05 turns)
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  void _increment() {
    setState(() {
      counter++;
    });
    // Trigger animation forward then reverse back to 1.0
    _controller.forward().then((_) => _controller.reverse());
  }

  void _decrement() {
    if (counter > 0) {
      setState(() {
        counter--;
      });
      _controller.forward().then((_) => _controller.reverse());
    }
  }

  void _reset() {
    setState(() {
      counter = 0;
    });
    _controller.forward().then((_) => _controller.reverse());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated Counter App'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Current Count:',
              style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Animated counter badge using ScaleTransition and RotationTransition
            RotationTransition(
              turns: _rotationAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '$counter',
                      key: const Key('counterText'),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Control Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  key: const Key('decrementButton'),
                  onPressed: _decrement,
                  icon: const Icon(Icons.remove),
                  label: const Text('Decrement'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  key: const Key('incrementButton'),
                  onPressed: _increment,
                  icon: const Icon(Icons.add),
                  label: const Text('Increment'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              key: const Key('resetCounterButton'),
              onPressed: _reset,
              child: const Text('Reset Counter'),
            ),
          ],
        ),
      ),
    );
  }
}

