import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/endereco_model.dart';

class ViaCepService {
  static const String _baseUrl = 'https://viacep.com.br/ws';

  Future<EnderecoModel> buscarCep(String cep) async {
    // Remove qualquer caractere que não seja número
    final cepLimpo = cep.replaceAll(RegExp(r'[^0-9]'), '');

    if (cepLimpo.length != 8) {
      throw Exception('O CEP deve conter exatamente 8 dígitos.');
    }

    final url = Uri.parse('$_baseUrl/$cepLimpo/json/');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        // O ViaCEP retorna status 200 com {"erro": true} quando o CEP não existe
        if (data.containsKey('erro') && data['erro'] == true) {
          throw Exception('CEP não encontrado na base de dados.');
        }

        return EnderecoModel.fromJson(data);
      } else {
        throw Exception('Erro na requisição: Código ${response.statusCode}');
      }
    } catch (e) {
      // Repassa a mensagem amigável ou captura falhas de rede (sem internet, timeout)
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Falha de conexão. Verifique sua internet.');
    }
  }
}