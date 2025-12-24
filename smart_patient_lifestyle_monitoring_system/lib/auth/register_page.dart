import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/input_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (response.user != null) {
        await Supabase.instance.client.from('profiles').insert({
          'id': response.user!.id,
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
        });
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Health Account")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              InputField(controller: _nameController, keyboardType: TextInputType.text, label: "Full Name", hint: "John Doe", icon: Icons.person),
              const SizedBox(height: 15),
              InputField(controller: _emailController, keyboardType: TextInputType.emailAddress, label: "Email", hint: "name@example.com", icon: Icons.email),
              const SizedBox(height: 15),
              InputField(controller: _passwordController, keyboardType: TextInputType.visiblePassword, label: "Password", hint: "********", icon: Icons.lock),
              const SizedBox(height: 30),
              ElevatedButton(onPressed: _isLoading ? null : _signUp, child: _isLoading ? const CircularProgressIndicator() : const Text("Register")),
            ],
          ),
        ),
      ),
    );
  }
}