import 'package:flutter/material.dart';
import 'supabase_service.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Staff Attendance PEPS-TECH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 4,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: const SupabaseDataScreen(),
    );
  }
}

class SupabaseDataScreen extends StatefulWidget {
  const SupabaseDataScreen({Key? key}) : super(key: key);

  @override
  State<SupabaseDataScreen> createState() => _SupabaseDataScreenState();
}

class _SupabaseDataScreenState extends State<SupabaseDataScreen> {
  final SupabaseService _service = SupabaseService();
  late Future<List<dynamic>> _futureData;
  final DateFormat _dateFormatter = DateFormat('MMM dd, yyyy hh:mm a');

  @override
  void initState() {
    super.initState();
    _futureData = _service.fetchData();
  }

  Future<void> _refreshData() async {
    setState(() {
      _futureData = _service.fetchData();
    });
  }

  String formatDateTime(String? dateTime) {
    if (dateTime == null) return 'N/A';
    return _dateFormatter.format(DateTime.parse(dateTime).toLocal());
  }

  String formatDuration(String? duration) {
    if (duration == null) return 'N/A';
    return duration.split('.').first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Staff Attendance",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: FutureBuilder<List<dynamic>>(
          future: _futureData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, 
                        size: 60, 
                        color: Colors.red
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Error: ${snapshot.error}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_off, 
                      size: 60, 
                      color: Colors.grey
                    ),
                    SizedBox(height: 16),
                    Text("No attendance records found"),
                  ],
                ),
              );
            }

            final data = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final record = data[index];
                final bool status = record["status"] ?? false;
                final String name = record["name"] ?? "No name";

                return Card(
                  elevation: 4,
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: status ? const Color.fromARGB(255, 155, 246, 158) : const Color.fromARGB(255, 226, 240, 20),
                      child: Icon(
                        status ? Icons.close : Icons.check,
                        color: status ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("RFID: ${record["rfid"] ?? 'N/A'}"),
                        Text(
                          "Created: ${formatDateTime(record["created_at"])}",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              "In Time",
                              formatDateTime(record["intime"]),
                              Icons.login,
                              Colors.green,
                            ),
                            const Divider(),
                            _buildInfoRow(
                              "Out Time",
                              formatDateTime(record["outtime"]),
                              Icons.logout,
                              Colors.red,
                            ),
                            const Divider(),
                            _buildInfoRow(
                              "Duration",
                              formatDuration(record["duration"]),
                              Icons.timer,
                              Colors.blue,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Text(
            "$label: ",
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}