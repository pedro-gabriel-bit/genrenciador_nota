
import 'package:flutter/material.dart';
import 'package:genrenciador_nota/models/nota.dart';
import 'package:genrenciador_nota/services/nota_storage_service.dart';
import 'package:genrenciador_nota/screens/nota_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final NotaStorageService _storage = NotaStorageService();

  String _notaSalva = '';
  String _tituloGerado = '';
  String _conteudoRestante = '';

  @override
  void initState() {
    super.initState();
    carregarNota();
  }

  // Separa a primeira linha (Título) do restante do texto (Conteúdo)
  void _processarTituloEConteudo(String textoCompleto) {
    final String limpo = textoCompleto.trim();

    if (limpo.isEmpty) {
      _tituloGerado = '';
      _conteudoRestante = '';
      return;
    }

    final List<String> linhas = limpo.split('\n');
    String primeiraLinha = linhas.first.trim();

    // Limita o título a 35 caracteres
    if (primeiraLinha.length > 35) {
      primeiraLinha = '${primeiraLinha.substring(0, 35)}...';
    }

    _tituloGerado = primeiraLinha;
    _conteudoRestante = linhas.length > 1
        ? linhas.sublist(1).join('\n').trim()
        : '';
  }

  Future<void> carregarNota() async {
    final String texto = await _storage.buscarNota();

    if (!mounted) return;

    setState(() {
      _notaSalva = texto;
      _controller.text = texto;
      _processarTituloEConteudo(texto);
    });
  }

  Future<void> salvarNota() async {
    final String texto = _controller.text.trim();

    if (texto.isEmpty) return;

    final linhas = texto.split('\n');
    final String titulo = linhas.first.trim();

    final String conteudo = linhas.length > 1
        ? linhas.sublist(1).join('\n').trim()
        : '';

    final nota = Nota(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      titulo: titulo,
      conteudo: conteudo,
    );

    await _storage.adicionarNota(nota);

    if (!mounted) return;

    setState(() {
      _notaSalva = texto;
      _processarTituloEConteudo(texto);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nota salva! Título: "$_tituloGerado"'),
      ),
    );
  }

  Future<void> apagarNota() async {
    await _storage.apagarNota();

    if (!mounted) return;

    setState(() {
      _notaSalva = '';
      _tituloGerado = '';
      _conteudoRestante = '';
      _controller.clear();
    });
  }

  // Abre a tela de cadastro de notas
  Future<void> _abrirCadastro() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotaFormScreen(),
      ),
    );

    if (resultado == true) {
      carregarNota();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Notas'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Escreva sua anotação (a primeira linha vira o título):',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Ex: Lista de compras\nArroz, feijão e café...',
              ),
            ),

            const SizedBox(height: 12),

            FilledButton.icon(
              onPressed: salvarNota,
              icon: const Icon(Icons.save),
              label: const Text('Salvar no dispositivo'),
            ),

            const SizedBox(height: 8),

            OutlinedButton.icon(
              onPressed: apagarNota,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Apagar nota salva'),
            ),

            const SizedBox(height: 28),

            const Text(
              'Nota salva:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            if (_notaSalva.isEmpty)
              const Text('Nenhuma nota salva.')
            else
              Card(
                elevation: 2,
                color: Colors.indigo.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _tituloGerado,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),

                      if (_conteudoRestante.isNotEmpty) ...[
                        const Divider(height: 16),
                        Text(
                          _conteudoRestante,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),

      // Botão flutuante para cadastrar uma nova nota
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirCadastro,
        tooltip: 'Cadastrar nota',
        child: const Icon(Icons.add),
      ),
    );
  }
}
