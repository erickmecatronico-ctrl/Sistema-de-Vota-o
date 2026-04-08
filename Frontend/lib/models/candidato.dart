class Candidato {
  final int id;
  final String nome;
  final int? numero;
  final String? fotoUrl;

  Candidato({required this.id, required this.nome, this.numero, this.fotoUrl});

  factory Candidato.fromJson(Map<String, dynamic> json) {
    return Candidato(
      id: json['id'],
      nome: json['nome'] ?? '',
      numero: json['numero'],
      fotoUrl: json['foto_url'],
    );
  }
}
