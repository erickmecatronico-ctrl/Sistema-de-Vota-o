import 'package:flutter/material.dart';
import '../models/candidato.dart';

class CandidateCard extends StatelessWidget {
  final Candidato candidato;
  final VoidCallback onTap;

  const CandidateCard({
    super.key,
    required this.candidato,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                child:
                    candidato.fotoUrl != null && candidato.fotoUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          candidato.fotoUrl!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.person, size: 80),
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                candidato.nome,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (candidato.numero != null) Text('Nº ${candidato.numero}'),
            ],
          ),
        ),
      ),
    );
  }
}
