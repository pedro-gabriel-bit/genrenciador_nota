import 'package:shared_preferences/shared_preferences.dart';

// Serviço: separaas regras de armazenamento dos widgets da tela

class NotaStorageService {
  // a chave funciona com o nome do espaço onde guardamos
  static const String chaveNota = 'nora_inicial';

  // sharedPreferencesAsync le e grava valores simples no dispositivo
  // final impede _perfs receba outra instacia depois de criada
  final SharedPreferencesAsync _perfs = SharedPreferencesAsync();

  // recebe o texto e o armazena, nao devolve resultado
  Future<void> salvarNota(String texto) async {
    // setString associa a String a chave escolhida
    await _perfs.setString(chaveNota, texto);
  }

  // recuperar a nota. retorna String, mesmo se nao existir valor
  Future<String> buscarNota() async {
    // string? siginifica que podemos ter retorno com String null
    final String? nota = await _perfs.getString(chaveNota);
    // ?? usamos o texto vazio caso a nota seja null
    return nota ?? '';
  }

  // exclui somente o valor salvo na chave  nota
  Future<void> apagarNota() async {
    await _perfs.remove(chaveNota);
  }
}
