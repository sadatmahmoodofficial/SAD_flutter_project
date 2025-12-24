import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/input_field.dart';
import '../utils/health_score.dart';

class EditHealthLogPage extends StatefulWidget {
  final Map<String, dynamic> log; // Pass the existing log data
  const EditHealthLogPage({super.key, required this.log});

  @override
  State<EditHealthLogPage> createState() => _EditHealthLogPageState();
}

class _EditHealthLogPageState extends State<EditHealthLogPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _sleepController;
  late TextEditingController _waterController;
  late TextEditingController _stressController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing data
    _sleepController = TextEditingController(text: widget.log['sleep_hours'].toString());
    _waterController = TextEditingController(text: widget.log['water_litres'].toString());
    _stressController = TextEditingController(text: widget.log['stress_level'].toString());
  }

  Future<void> _updateLog() async {
  if (!_formKey.currentState!.validate()) return;
  setState(() => _isLoading = true);

  final double newSleep = double.parse(_sleepController.text);
  final double newWater = double.parse(_waterController.text);
  final int newStress = int.parse(_stressController.text);

  final String newInsight = HealthScore.getInsight(
    sleep: newSleep, 
    water: newWater, 
    stress: newStress
  );

  try {
    await Supabase.instance.client.from('health_logs').update({
      'sleep_hours': newSleep,
      'water_litres': newWater,
      'stress_level': newStress,
      'insight_message': newInsight,
    }).eq('id', widget.log['id']);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Updated to: $newInsight"))
      );
      Navigator.pop(context, true);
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
      appBar: AppBar(title: const Text("Edit Health Entry")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              InputField(controller: _sleepController, keyboardType: TextInputType.number, label: "Sleep (Hours)", hint: "e.g. 8", icon: Icons.bedtime),
              const SizedBox(height: 15),
              InputField(controller: _waterController, keyboardType: TextInputType.number, label: "Water (Litres)", hint: "e.g. 3.0", icon: Icons.water_drop),
              const SizedBox(height: 15),
              InputField(controller: _stressController, keyboardType: TextInputType.number, label: "Stress Level (1-5)", hint: "Update stress", icon: Icons.psychology),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _updateLog,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.blueAccent),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Update Log", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}