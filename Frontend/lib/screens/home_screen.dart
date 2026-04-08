import 'package:flutter/material.dart';
import '../models/eleitor.dart';
import '../services/api_service.dart';
import 'voting_screen.dart';
import 'admin_login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final cpfController = TextEditingController();
  final codigoController = TextEditingController();
  bool carregando = false;

  @override
  void dispose() {
    cpfController.dispose();
    codigoController.dispose();
    super.dispose();
  }

  Future<void> validar() async {
    final cpf = cpfController.text.trim();
    final codigo = codigoController.text.trim();

    if (cpf.isEmpty || codigo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe CPF e código de verificação')),
      );
      return;
    }

    setState(() => carregando = true);

    try {
      final response = await ApiService.validarEleitor(
        cpf: cpf,
        codigoVerificacao: codigo,
      );

      debugPrint('VALIDAR ELEITOR RESPONSE: $response');

      if (!mounted) return;

      if (response['success'] == true && response['data'] != null) {
        final eleitor = Eleitor.fromJson(response['data']);

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => VotingScreen(eleitor: eleitor)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message']?.toString() ?? 'Dados inválidos'),
          ),
        );
      }
    } catch (e) {
      debugPrint('ERRO AO VALIDAR ELEITOR: $e');

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) {
        setState(() => carregando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema de Votação'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
              );
            },
            child: const Text(
              'ADM',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Image.asset('assets/imagem/logo.png', width: 300, height: 300),
                TextField(
                  controller: cpfController,
                  decoration: const InputDecoration(
                    labelText: 'CPF',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: codigoController,
                  decoration: const InputDecoration(
                    labelText: 'Código de verificação',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: carregando ? null : validar,
                    child: carregando
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Entrar para votar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
