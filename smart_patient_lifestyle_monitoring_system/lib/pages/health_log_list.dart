import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'edit_health_log.dart';

class HealthLogListPage extends StatefulWidget {
  const HealthLogListPage({super.key});

  @override
  State<HealthLogListPage> createState() => _HealthLogListPageState();
}

class _HealthLogListPageState extends State<HealthLogListPage> {
  final _supabase = Supabase.instance.client;

  // Function to delete a log and refresh the UI
  Future<void> _deleteLog(int id) async {
    try {
      await _supabase.from('health_logs').delete().eq('id', id);
      setState(() {
        // Triggering setState refreshes the FutureBuilder
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Entry deleted successfully")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error deleting: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Health History"),
        backgroundColor: Colors.blueGrey[900],
      ),
      body: FutureBuilder(
        future: _supabase
            .from('health_logs')
            .select()
            .eq('user_id', _supabase.auth.currentUser!.id)
            .order('log_date', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final logs = snapshot.data as List<dynamic>?;

          if (logs == null || logs.isEmpty) {
            return const Center(
              child: Text("No health logs found. Start by adding one!"),
            );
          }

          return ListView.builder(
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              return Card(
                color: Colors.blueGrey[800],
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  onTap: () async {
                    bool? updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditHealthLogPage(log: log),
                      ),
                    );

                    if (updated == true) {
                      setState(() {});
                    }
                  },
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: Icon(Icons.edit_note, color: Colors.white),
                  ),
                  title: Text(
                    "Date: ${log['log_date']}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Insight: ${log['insight_message']}",
                          style: const TextStyle(
                              color: Colors.blueAccent,
                              fontStyle: FontStyle.italic),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Water: ${log['water_litres']}L | Sleep: ${log['sleep_hours']}h | Stress: ${log['stress_level']}",
                          style: TextStyle(color: Colors.grey[400], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Delete Entry?"),
                          content: const Text("This action cannot be undone."),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _deleteLog(log['id']);
                              },
                              child: const Text("Delete",
                                  style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}