import 'dart:convert';

import 'package:genrenciador_nota/models/nota.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Serviço: separas regras de armazenamento dos widgets da tela

class NotaStorageService {
  // a chave funciona com o nome do espaço onde guardamos
  static const String chaveAntiga = 'nota_inicial';
  static const String chaveNota = 'lista_notas';

  // sharedPreferencesAsync le e grava valores simples no dispositivo
  // final impede _perfs receba outra instícia depois de criada
  final SharedPreferencesAsync _perfs = SharedPreferencesAsync();

  // future<List<Nota>> indica que no futuro vira uma lista
  // async permite que use await durante a leitura do dispositivo
  Future<List<Nota>> listarNotas() async {
    // permitir o texto ou null
    final String? texto = await _perfs.getString(chaveNota);
    // se nao ha lista salva, verificamos a nota da aula 1
    if (texto == null) {
      final String? antiga = await _perfs.getString(chaveAntiga);
      // tratando lista null ou espaço
      if (antiga == null || antiga.trim().isEmpty) {
        return []; // pode retornar lista vazia caso esteja null
      }

      // transformando a anotação antiga em uma nota completa
      final Nota primeira = Nota(
        // horário em microssegundos gerar um identificador simples
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        titulo: 'minha primeira nota',
        conteudo: antiga,
      );

      // salvar a nota no formato novo e remover a chave antiga
      await salvarLista([primeira]);
      await _perfs.remove(chaveAntiga);
      return [primeira]; //devolvemos a nota convertida
    }

    final List<dynamic> dados = jsonDecode(texto) as List<dynamic>;

    // map() percorrer cada elemento e transformar em nota
    // .tolist() materializa o resultado como lista dart
    return dados.map((item) {
      return Nota.fromMap(item as Map<String, dynamic>);
    }).toList();
  }

  // recebe a lista completa e grava a sua versão atualizada
  Future<void> salvarLista(List<Nota> notas) async {
    // convertê cada objeto Nota para Map com o toMap().
    final List<Map<String, dynamic>> dados = notas.map((nota) {
      return nota.toMap();
    }).toList();

    // JsonEncode transformamos a lista de Maps em texto Json
    final String texto = jsonEncode(dados);
    // await aguardar a conclusão da gravação no dispositivo
    await _perfs.setString(chaveNota, texto);
  }

  // acrescenta uma nova nota sem apagar os registros anteriores
  Future<void> adicionarNota(Nota novaNota) async {
    final List<Nota> notas = await listarNotas();
    notas.add(novaNota);
    await salvarLista(notas);
  }

  // recuperar a nota. retorna String, mesmo se nao existir valor
  Future<String> buscarNota() async {
    // string? significa que podemos ter retorno com String null
    final String? nota = await _perfs.getString(chaveNota);
    // ?? usamos o texto vazio caso a nota seja null
    return nota ?? '';
  }

  // exclui somente o valor salvo na chave  nota
  Future<void> apagarNota() async {
    await _perfs.remove(chaveNota);
  }
}
