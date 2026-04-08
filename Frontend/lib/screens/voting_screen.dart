import 'package:flutter/material.dart';
import '../models/candidato.dart';
import '../models/eleitor.dart';
import '../services/api_service.dart';
import 'confirm_vote_screen.dart';

class VotingScreen extends StatefulWidget {
  final Eleitor eleitor;

  const VotingScreen({super.key, required this.eleitor});

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  bool loading = true;
  String? erro;
  List<Candidato> candidatos = [];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      mostrarAviso();
    });

    carregar();
  }

  void mostrarAviso() {
    showDialog(
      context: context,
      barrierDismissible: false, // 🔒 obriga o usuário ler
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Sistema de Eleição\nDemonstração CIPA',
            textAlign: TextAlign.center,
          ),
          content: Text(
            'Seja bem-vindo ${widget.eleitor.nome}!\n\n'
            'A votação terá início às 08:00 do dia 29 de Abril e '
            'término às 17:00 do dia 29 de Abril (horário de Brasília).',
            textAlign: TextAlign.center,
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Continuar'),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> carregar() async {
    setState(() {
      loading = true;
      erro = null;
    });

    try {
      final response = await ApiService.listarCandidatos();

      debugPrint('LISTAR CANDIDATOS RESPONSE: $response');

      if (response['success'] == true && response['data'] != null) {
        final lista = response['data'] as List;

        candidatos = lista.map((e) => Candidato.fromJson(e)).toList();
      } else {
        erro = response['message'] ?? 'Erro ao carregar candidatos';
      }
    } catch (e) {
      erro = 'Erro: $e';
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  void selecionarCandidato(Candidato candidato) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ConfirmVoteScreen(eleitor: widget.eleitor, candidato: candidato),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolha seu candidato')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : erro != null
          ? Center(child: Text(erro!))
          : candidatos.isEmpty
          ? const Center(child: Text('Nenhum candidato cadastrado'))
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 0.85,
              ),
              itemCount: candidatos.length,
              itemBuilder: (context, index) {
                final candidato = candidatos[index];

                return Center(
                  child: InkWell(
                    onTap: () => selecionarCandidato(candidato),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 160,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min, // 🔥 ESSENCIAL
                        children: [
                          SizedBox(
                            height: 90,
                            width: 90,
                            child:
                                candidato.fotoUrl != null &&
                                    candidato.fotoUrl!.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      candidato.fotoUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.person, size: 50),
                                    ),
                                  )
                                : const Icon(Icons.person, size: 50),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            candidato.nome,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Nº ${candidato.numero ?? '-'}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
