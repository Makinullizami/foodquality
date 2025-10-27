import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final DatabaseReference _historyRef = FirebaseDatabase.instance.ref(
    "Amonia_sensor_history",
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Riwayat Sensor"),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: StreamBuilder(
        stream: _historyRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasData &&
              !snapshot.hasError &&
              snapshot.data!.snapshot.value != null) {
            final data = Map<String, dynamic>.from(
              (snapshot.data! as DatabaseEvent).snapshot.value as Map,
            );

            final entries = data.entries.toList()
              ..sort((a, b) => b.value['time'].compareTo(a.value['time']));

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final value = entries[index].value['value'];
                final time = DateTime.tryParse(entries[index].value['time']);
                final formatted = time != null
                    ? DateFormat('dd MMM yyyy, HH:mm:ss').format(time)
                    : "-";

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (value > 30) ? Colors.red : Colors.teal,
                      child: const Icon(Icons.analytics, color: Colors.white),
                    ),
                    title: Text(
                      "Kadar: ${value.toString()} ppm",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      formatted,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              },
            );
          }

          return const Center(
            child: Text(
              "Belum ada data riwayat",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }
}
