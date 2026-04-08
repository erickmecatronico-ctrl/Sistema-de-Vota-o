import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool loading = true;
  String? erro;

  Map<String, dynamic>? dashboardData;
  List<dynamic> candidatos = [];

  final TextEditingController nomeController = TextEditingController();
  final TextEditingController numeroController = TextEditingController();

  bool salvandoCandidato = false;
  String? imagemSelecionadaPath;
  String? imagemSelecionadaNome;

  @override
  void initState() {
    super.initState();
    carregarTudo();
  }

  @override
  void dispose() {
    nomeController.dispose();
    numeroController.dispose();
    super.dispose();
  }

  Future<void> carregarTudo() async {
    setState(() {
      loading = true;
      erro = null;
    });

    try {
      final dashboardResponse = await ApiService.dashboard();
      final candidatosResponse = await ApiService.listarCandidatos();

      if (dashboardResponse['success'] == true) {
        dashboardData = dashboardResponse['data'];
      } else {
        erro =
            dashboardResponse['message']?.toString() ??
            'Erro ao carregar dashboard';
      }

      if (candidatosResponse['success'] == true) {
        candidatos = candidatosResponse['data'] ?? [];
      } else {
        candidatos = [];
      }
    } catch (e) {
      erro = e.toString();
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> selecionarImagem() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
      withData: false,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        imagemSelecionadaPath = result.files.single.path;
        imagemSelecionadaNome = result.files.single.name;
      });
    }
  }

  Future<void> cadastrarCandidato() async {
    final nome = nomeController.text.trim();
    final numero = numeroController.text.trim();

    if (nome.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome do candidato')),
      );
      return;
    }

    setState(() => salvandoCandidato = true);

    try {
      final response = await ApiService.cadastrarCandidato(
        nome: nome,
        numero: numero,
        imagePath: imagemSelecionadaPath,
      );

      if (!mounted) return;

      if (response['success'] == true) {
        nomeController.clear();
        numeroController.clear();

        setState(() {
          imagemSelecionadaPath = null;
          imagemSelecionadaNome = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message'] ?? 'Candidato cadastrado com sucesso',
            ),
          ),
        );

        await carregarTudo();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Erro ao cadastrar candidato'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) {
        setState(() => salvandoCandidato = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final resumo = dashboardData?['resumo'] ?? {};
    final resultadoCandidatos =
        (dashboardData?['resultado_candidatos'] as List?) ?? [];
    final votaram = (dashboardData?['votaram'] as List?) ?? [];
    final naoVotaram = (dashboardData?['nao_votaram'] as List?) ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard ADM'),
        actions: [
          IconButton(onPressed: carregarTudo, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : erro != null
          ? Center(child: Text('Erro: $erro'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _secaoCadastroCandidato(),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _cardResumo(
                        'Total Eleitores',
                        '${resumo['total_eleitores'] ?? 0}',
                      ),
                      _cardResumo('Votaram', '${resumo['total_votaram'] ?? 0}'),
                      _cardResumo(
                        'Não votaram',
                        '${resumo['total_nao_votaram'] ?? 0}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _secaoListaCandidatos(),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(blurRadius: 8, color: Colors.black12),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Resultado por candidato',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 320,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY:
                                  ((resultadoCandidatos.isEmpty)
                                          ? 1
                                          : resultadoCandidatos
                                                .map(
                                                  (e) =>
                                                      int.tryParse(
                                                        e['votos'].toString(),
                                                      ) ??
                                                      0,
                                                )
                                                .reduce(
                                                  (a, b) => a > b ? a : b,
                                                ))
                                      .toDouble() +
                                  1,
                              titlesData: FlTitlesData(
                                leftTitles: const AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 35,
                                  ),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 50,
                                    getTitlesWidget: (value, meta) {
                                      final index = value.toInt();

                                      if (index < 0 ||
                                          index >= resultadoCandidatos.length) {
                                        return const SizedBox.shrink();
                                      }

                                      final candidato =
                                          resultadoCandidatos[index];
                                      final nome =
                                          candidato['nome']?.toString() ?? '';

                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: Text(
                                          nome,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              gridData: FlGridData(show: true),
                              borderData: FlBorderData(show: true),
                              barGroups: List.generate(
                                resultadoCandidatos.length,
                                (index) {
                                  final item = resultadoCandidatos[index];
                                  final votos =
                                      int.tryParse(item['votos'].toString()) ??
                                      0;

                                  return BarChartGroupData(
                                    x: index,
                                    barRods: [
                                      BarChartRodData(
                                        toY: votos.toDouble(),
                                        width: 32,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _secaoEleitores(
                          titulo: 'Quem votou',
                          dados: votaram,
                          icone: Icons.check_circle,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _secaoEleitores(
                          titulo: 'Quem não votou',
                          dados: naoVotaram,
                          icone: Icons.cancel,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _secaoCadastroCandidato() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cadastrar candidato',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nomeController,
            decoration: const InputDecoration(
              labelText: 'Nome do candidato',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: numeroController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Número',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: selecionarImagem,
                icon: const Icon(Icons.attach_file),
                label: const Text('Selecionar imagem'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  imagemSelecionadaNome ?? 'Nenhuma imagem selecionada',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (imagemSelecionadaPath != null)
            Container(
              height: 140,
              width: 140,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(imagemSelecionadaPath!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: 220,
            height: 45,
            child: ElevatedButton(
              onPressed: salvandoCandidato ? null : cadastrarCandidato,
              child: salvandoCandidato
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Salvar candidato'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _secaoListaCandidatos() {
    final resultadoCandidatos =
        (dashboardData?['resultado_candidatos'] as List?) ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Candidatos cadastrados',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          candidatos.isEmpty
              ? const Text('Nenhum candidato cadastrado')
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: candidatos.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final item = candidatos[index];
                    final foto = item['foto_url']?.toString() ?? '';

                    // 🔥 BUSCA OS VOTOS DO CANDIDATO
                    final resultado = resultadoCandidatos.firstWhere(
                      (r) => r['id'] == item['id'],
                      orElse: () => {'votos': 0},
                    );

                    final votos =
                        int.tryParse(resultado['votos'].toString()) ?? 0;

                    return ListTile(
                      leading: foto.isNotEmpty
                          ? CircleAvatar(
                              backgroundImage: NetworkImage(foto),
                              onBackgroundImageError: (_, __) {},
                            )
                          : const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(item['nome']?.toString() ?? ''),
                      subtitle: Text('Votos: $votos'),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _secaoEleitores({
    required String titulo,
    required List dados,
    required IconData icone,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          dados.isEmpty
              ? const Text('Nenhum registro encontrado')
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: dados.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final item = dados[index];
                    return ListTile(
                      leading: Icon(icone),
                      title: Text(item['nome']?.toString() ?? ''),
                      subtitle: Text('CPF: ${item['cpf']?.toString() ?? ''}'),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _cardResumo(String titulo, String valor) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          Text(
            valor,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
