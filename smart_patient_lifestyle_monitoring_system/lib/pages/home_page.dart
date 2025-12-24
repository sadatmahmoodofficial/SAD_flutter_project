import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_page.dart';
import 'add_health_log.dart';
import 'health_log_list.dart';
import 'health_tips_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> _getProfile() async {
    final user = _supabase.auth.currentUser;
    return await _supabase.from('profiles').select().eq('id', user!.id).single();
  }

  Future<Map<String, double>> _getHealthStats() async {
    final user = _supabase.auth.currentUser;
    final data = await _supabase
        .from('health_logs')
        .select('sleep_hours, water_litres')
        .eq('user_id', user!.id);

    if (data.isEmpty) return {'avgSleep': 0.0, 'avgWater': 0.0};

    double totalSleep = 0;
    double totalWater = 0;
    for (var row in data) {
      totalSleep += (row['sleep_hours'] as num).toDouble();
      totalWater += (row['water_litres'] as num).toDouble();
    }

    return {
      'avgSleep': totalSleep / data.length,
      'avgWater': totalWater / data.length,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Health Dashboard"),
        backgroundColor: Colors.blueGrey[900],
        actions: [
          IconButton(
            onPressed: () => _supabase.auth.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            FutureBuilder(
              future: _getProfile(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator();
                }
                final profile = snapshot.data;
                return Card(
                  color: Colors.blueGrey[800],
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(
                      "Welcome, ${profile?['name'] ?? 'User'}",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "Email: ${profile?['email']}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 20),

            FutureBuilder<Map<String, double>>(
              future: _getHealthStats(),
              builder: (context, snapshot) {
                final stats = snapshot.data ?? {'avgSleep': 0.0, 'avgWater': 0.0};
                return Row(
                  children: [
                    _buildStatCard(
                      "Avg Sleep", 
                      "${stats['avgSleep']!.toStringAsFixed(1)}h", 
                      Icons.bedtime, 
                      Colors.purpleAccent
                    ),
                    const SizedBox(width: 10),
                    _buildStatCard(
                      "Avg Water", 
                      "${stats['avgWater']!.toStringAsFixed(1)}L", 
                      Icons.water_drop, 
                      Colors.blueAccent
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                _buildMenuCard(context, "Log Health", Icons.add_chart, const AddHealthLogPage()),
                _buildMenuCard(context, "History", Icons.history, const HealthLogListPage()),
                _buildMenuCard(context, "Profile", Icons.settings, const ProfilePage()),
                _buildMenuCard(context, "Health Tips", Icons.lightbulb, const HealthTipsPage()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        color: Colors.blueGrey[800],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(
                value, 
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)
              ),
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Widget? page) {
    return GestureDetector(
      onTap: () => page != null 
          ? Navigator.push(context, MaterialPageRoute(builder: (context) => page)) 
          : null,
      child: Card(
        color: Colors.blueGrey[700],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.blueAccent),
            const SizedBox(height: 10),
            Text(
              title, 
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
            ),
          ],
        ),
      ),
    );
  }
}