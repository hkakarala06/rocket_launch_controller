// lib/main.dart
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rocket Launch Controller',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LaunchController(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class LaunchController extends StatefulWidget {
  const LaunchController({super.key});
  @override
  _LaunchControllerState createState() => _LaunchControllerState();
}

class _LaunchControllerState extends State<LaunchController> {
  int _counter = 0;
  bool _liftoffDialogShown = false;

  // Helper: determine text color based on counter
  Color _counterColor() {
    if (_counter == 0) return Colors.red;
    if (_counter > 50) return Colors.green;
    return Colors.orange; // 1..50
  }

  // Safely set counter clamped to [0,100]; trigger liftoff when exactly 100
  void _setCounter(int newValue) {
    if (newValue < 0) newValue = 0;
    if (newValue > 100) newValue = 100;

    final previous = _counter;
    setState(() {
      _counter = newValue;
    });

    // If we just reached 100, trigger liftoff dialog (once)
    if (_counter == 100 && previous != 100) {
      _showLiftoffDialog();
    }
  }

  void _increment() => _setCounter(_counter + 1);
  void _decrement() => _setCounter(_counter - 1);
  void _reset() {
    setState(() {
      _counter = 0;
      _liftoffDialogShown = false;
    });
  }

  // Liftoff: show popup dialog (bonus). Prevent repeated dialogs by flag.
  void _showLiftoffDialog() {
    if (_liftoffDialogShown) return;
    _liftoffDialogShown = true;

    showDialog(
      context: context,
      barrierDismissible: false, // force user to acknowledge
      builder: (ctx) {
        return AlertDialog(
          title: const Text('🚀 LIFTOFF!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'Congratulations — the rocket has launched!',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12),
              Text('🎉 Mission accomplished', textAlign: TextAlign.center),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(); // close dialog
              },
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _reset(); // restart mission
              },
              child: const Text('Restart Mission'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool atMax = _counter >= 100;

    return Scaffold(
      appBar: AppBar(title: const Text('Rocket Launch Controller')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Big display container
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Column(
                  children: [
                    // Main text: either LIFTOFF! or the numeric counter
                    Text(
                      atMax ? 'LIFTOFF!' : '$_counter',
                      style: TextStyle(
                        fontSize: atMax ? 48 : 64,
                        fontWeight: FontWeight.bold,
                        color: atMax ? Colors.deepPurple : _counterColor(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Subtitle when not at liftoff
                    if (!atMax)
                      Text(
                        'Fuel level (${_counter.toString()}/100)',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    const SizedBox(height: 16),
                    // Slider (hidden at LIFTOFF to emphasize the message)
                    if (!atMax)
                      Slider(
                        min: 0,
                        max: 100,
                        value: _counter.toDouble(),
                        onChanged: (double val) {
                          _setCounter(val.round());
                        },
                        activeColor: Colors.blue,
                        inactiveColor: Colors.red,
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Buttons row: Ignite, Decrement, Reset
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Ignite +1
                  ElevatedButton.icon(
                    onPressed: atMax ? null : _increment,
                    icon: const Icon(Icons.whatshot),
                    label: const Text('Ignite +1'),
                  ),
                  const SizedBox(width: 12),

                  // Decrement -1 (cannot go below 0 because _setCounter clamps)
                  ElevatedButton.icon(
                    onPressed: _decrement,
                    icon: const Icon(Icons.remove),
                    label: const Text('Decrement -1'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade700,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Reset
                  ElevatedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Small helper text / safety
              Text(
                'Counter is clamped between 0 and 100. Reach 100 to launch.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
