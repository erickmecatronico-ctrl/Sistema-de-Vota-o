class Eleitor {
  final int id;
  final String nome;
  final String cpf;

  Eleitor({required this.id, required this.nome, required this.cpf});

  factory Eleitor.fromJson(Map<String, dynamic> json) {
    return Eleitor(
      id: json['id'],
      nome: json['nome'] ?? '',
      cpf: json['cpf'] ?? '',
    );
  }
}
