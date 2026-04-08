import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1/votacao/Backend';

  static Future<Map<String, dynamic>> cadastrarCandidato({
    required String nome,
    required String numero,
    required String? imagePath,
  }) async {
    final uri = Uri.parse('$baseUrl/candidato/cadastrar.php');

    final request = http.MultipartRequest('POST', uri);
    request.fields['nome'] = nome;
    request.fields['numero'] = numero;

    if (imagePath != null && imagePath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('foto', imagePath));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    try {
      return jsonDecode(response.body);
    } catch (_) {
      return {
        'success': false,
        'message': 'Resposta inválida do servidor',
        'data': response.body,
      };
    }
  }

  static Future<Map<String, dynamic>> validarEleitor({
    required String cpf,
    required String codigoVerificacao,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/eleitor/validar_eleitor.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'cpf': cpf, 'codigo_verificacao': codigoVerificacao}),
    );

    print('STATUS VALIDAR ELEITOR: ${response.statusCode}');
    print('BODY VALIDAR ELEITOR: ${response.body}');

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> listarCandidatos() async {
    final response = await http.get(
      Uri.parse('$baseUrl/candidato/listar.php'),
      headers: {'Content-Type': 'application/json'},
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> dashboard() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/dashboard.php'),
      headers: {'Content-Type': 'application/json'},
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> adminLogin({
    required String login,
    required String senha,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/admin_login.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'login': login, 'senha': senha}),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> registrarVoto({
    required int eleitorId,
    required int candidatoId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/eleitor/registrar_voto.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'eleitor_id': eleitorId, 'candidato_id': candidatoId}),
    );

    return jsonDecode(response.body);
  }
}
