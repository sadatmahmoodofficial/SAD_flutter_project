import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/input_field.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    final data = await Supabase.instance.client.from('profiles').select().eq('id', user!.id).single();
    setState(() {
      _nameController.text = data['name'] ?? '';
      _ageController.text = data['age']?.toString() ?? '';
      _weightController.text = data['weight_kg']?.toString() ?? '';
    });
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await Supabase.instance.client.from('profiles').update({
        'name': _nameController.text.trim(),
        'age': int.parse(_ageController.text),
        'weight_kg': double.parse(_weightController.text),
      }).eq('id', Supabase.instance.client.auth.currentUser!.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile Updated!")));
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
      appBar: AppBar(title: const Text("My Health Profile")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              InputField(controller: _nameController, keyboardType: TextInputType.text, label: "Full Name", hint: "Enter Name", icon: Icons.person),
              const SizedBox(height: 15),
              InputField(
                controller: _ageController, 
                keyboardType: TextInputType.number, 
                label: "Age", hint: "Your Age", icon: Icons.cake,
                validator: (value) => (value == null || value.isEmpty) ? "Required" : null,
              ),
              const SizedBox(height: 15),
              InputField(
                controller: _weightController, 
                keyboardType: TextInputType.number, 
                label: "Weight (kg)", hint: "Your Weight", icon: Icons.monitor_weight,
                validator: (value) => (value == null || value.isEmpty) ? "Required" : null,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _updateProfile,
                child: _isLoading ? const CircularProgressIndicator() : const Text("Save Profile Changes"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}