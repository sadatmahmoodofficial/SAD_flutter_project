import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/input_field.dart';
import '../utils/health_score.dart';

class AddHealthLogPage extends StatefulWidget {
  const AddHealthLogPage({super.key});

  @override
  State<AddHealthLogPage> createState() => _AddHealthLogPageState();
}

class _AddHealthLogPageState extends State<AddHealthLogPage> {
  final _formKey = GlobalKey<FormState>();
  final _sleepController = TextEditingController();
  final _waterController = TextEditingController();
  final _stressController = TextEditingController();
  bool _isLoading = false;

  Future<void> _saveLog() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final sleep = double.parse(_sleepController.text);
    final water = double.parse(_waterController.text);
    final stress = int.parse(_stressController.text);

    // Automated Insight Generation
    final insight = HealthScore.getInsight(sleep: sleep, water: water, stress: stress);

    try {
      await Supabase.instance.client.from('health_logs').insert({
        'user_id': Supabase.instance.client.auth.currentUser!.id,
        'sleep_hours': sleep,
        'water_litres': water,
        'stress_level': stress,
        'insight_message': insight,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Log Saved: $insight")));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("New Health Log")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              InputField(controller: _sleepController, keyboardType: TextInputType.number, label: "Sleep (Hours)", hint: "e.g. 7.5", icon: Icons.bedtime),
              const SizedBox(height: 15),
              InputField(controller: _waterController, keyboardType: TextInputType.number, label: "Water (Litres)", hint: "e.g. 2.5", icon: Icons.water_drop),
              const SizedBox(height: 15),
              InputField(controller: _stressController, keyboardType: TextInputType.number, label: "Stress Level (1-5)", hint: "1 is Low, 5 is High", icon: Icons.psychology),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveLog,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: _isLoading ? const CircularProgressIndicator() : const Text("Save Log & Generate Insight"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}