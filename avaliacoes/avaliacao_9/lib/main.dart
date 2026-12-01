import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/endereco_model.dart';
import 'services/via_cep_service.dart';

void main() {
  runApp(const BuscaCepApp());
}

class BuscaCepApp extends StatelessWidget {
  const BuscaCepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consulta CEP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ConsultaCepPage(),
    );
  }
}

class ConsultaCepPage extends StatefulWidget {
  const ConsultaCepPage({super.key});

  @override
  State<ConsultaCepPage> createState() => _ConsultaCepPageState();
}

class _ConsultaCepPageState extends State<ConsultaCepPage> {
  final TextEditingController _cepController = TextEditingController();
  final ViaCepService _viaCepService = ViaCepService();

  EnderecoModel? _endereco;
  String? _mensagemErro;
  bool _carregando = false;

  Future<void> _consultar() async {
    // Fecha o teclado virtual
    FocusScope.of(context).unfocus();

    setState(() {
      _carregando = true;
      _mensagemErro = null;
      _endereco = null;
    });

    try {
      final resultado = await _viaCepService.buscarCep(_cepController.text);
      setState(() {
        _endereco = resultado;
      });
    } catch (e) {
      setState(() {
        // Remove o prefixo "Exception: " para exibir uma mensagem limpa
        _mensagemErro = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _carregando = false;
      });
    }
  }

  @override
  void dispose() {
    _cepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscador de CEP'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _cepController,
              keyboardType: TextInputType.number,
              maxLength: 8,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Digite o CEP',
                hintText: 'Ex: 01001000',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              onSubmitted: (_) => _consultar(),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _carregando ? null : _consultar,
              icon: const Icon(Icons.search),
              label: const Text('Buscar Endereço'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 24),

            // Estado 1: Carregando
            if (_carregando)
              const Center(child: CircularProgressIndicator()),

            // Estado 2: Erro
            if (_mensagemErro != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _mensagemErro!,
                          style: TextStyle(color: Colors.red.shade900),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Estado 3: Sucesso
            if (_endereco != null)
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _linhaInfo('CEP:', _endereco!.cep),
                      _linhaInfo('Logradouro:', _endereco!.logradouro),
                      if (_endereco!.complemento.isNotEmpty)
                        _linhaInfo('Complemento:', _endereco!.complemento),
                      _linhaInfo('Bairro:', _endereco!.bairro),
                      _linhaInfo(
                        'Cidade/UF:',
                        '${_endereco!.localidade} - ${_endereco!.uf}',
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _linhaInfo(String rotulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 16, color: Colors.black87),
          children: [
            TextSpan(
              text: '$rotulo ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: valor.isEmpty ? 'Não informado' : valor),
          ],
        ),
      ),
    );
  }
}