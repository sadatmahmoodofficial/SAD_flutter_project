import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HealthTipsPage extends StatelessWidget {
  const HealthTipsPage({super.key});

  Future<List<String>> _generateTips() async {
    final user = Supabase.instance.client.auth.currentUser;
    final response = await Supabase.instance.client
        .from('health_logs')
        .select()
        .eq('user_id', user!.id)
        .order('log_date', ascending: false)
        .limit(3);

    List<String> tips = [
      "Stay active: Aim for at least 30 minutes of movement daily.",
      "Balanced diet: Include more leafy greens in your meals.",
      "Consistency is key: Try to log your health data at the same time every day."
    ];

    if (response.isNotEmpty) {
      double avgSleep = 0;
      double avgWater = 0;
      for (var log in response) {
        avgSleep += log['sleep_hours'];
        avgWater += log['water_litres'];
      }
      avgSleep /= response.length;
      avgWater /= response.length;

      if (avgSleep < 7) {
        tips.insert(0, "🚨 Trend Alert: You've been sleeping less than 7 hours. Try a digital detox 30 mins before bed.");
      }
      if (avgWater < 2) {
        tips.insert(0, "🚨 Trend Alert: Your hydration is low. Carry a reusable water bottle to remind you to drink.");
      }
    }

    return tips;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(title: const Text("Smart Health Tips"), backgroundColor: Colors.blueGrey[900]),
      body: FutureBuilder<List<String>>(
        future: _generateTips(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              return Card(
                color: Colors.blueGrey[800],
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.lightbulb, color: Colors.amber),
                  title: Text(snapshot.data![index], style: const TextStyle(color: Colors.white)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}