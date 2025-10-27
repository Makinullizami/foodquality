import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  final DatabaseReference _sensorRef = FirebaseDatabase.instance.ref(
    "Amonia_sensor/Value_ppm",
  );
  final DatabaseReference _historyRef = FirebaseDatabase.instance.ref(
    "Amonia_sensor_history",
  );

  double? _value;
  double? _lastSavedValue;
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: Colors.red.shade400,
      end: Colors.red.shade900,
    ).animate(_controller);

    _sensorRef.onValue.listen((event) {
      if (event.snapshot.exists) {
        final double newValue =
            double.tryParse(event.snapshot.value.toString()) ?? 0;
        setState(() => _value = newValue);

        if (_lastSavedValue != newValue) {
          _saveHistory(newValue);
          _lastSavedValue = newValue;
        }
      }
    });
  }

  Future<void> _saveHistory(double value) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      await _historyRef.push().set({"value": value, "time": now});
    } catch (e) {
      debugPrint("Gagal menyimpan riwayat: $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Fungsi untuk menentukan status berdasarkan kadar amonia
  Map<String, dynamic> _getStatus(double value) {
    if (value > 30) {
      return {
        "text": "🚨 Bahaya! Kadar amonia tinggi!",
        "color": Colors.red,
        "icon": Icons.warning_amber_rounded,
      };
    } else if (value > 15) {
      return {
        "text": "⚠️ Waspada! Kadar amonia mulai meningkat!",
        "color": Colors.orange,
        "icon": Icons.error_outline,
      };
    } else {
      return {
        "text": "✅ Aman — kadar amonia normal",
        "color": Colors.green,
        "icon": Icons.eco,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat(
      'dd MMM yyyy, HH:mm:ss',
    ).format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text("Dashboard"),
        centerTitle: true,
      ),
      body: Center(
        child: _value == null
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24.0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  width: 330,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.2),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _getStatus(_value!)["icon"],
                        color: _getStatus(_value!)["color"],
                        size: 70,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Kadar Amonia (ppm)",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 600),
                        child: Text(
                          _value!.toStringAsFixed(2),
                          key: ValueKey(_value),
                          style: TextStyle(
                            fontSize: 60,
                            fontWeight: FontWeight.bold,
                            color: _getStatus(_value!)["color"],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Diperbarui: $formattedDate",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Status dinamis berdasarkan kondisi
                      AnimatedBuilder(
                        animation: _colorAnimation,
                        builder: (context, child) {
                          final status = _getStatus(_value!);
                          final isDanger = _value! > 30;

                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isDanger
                                  ? _colorAnimation.value
                                  : status["color"],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status["text"],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
