class Nota {
  final String id;
  final String titulo;
  final String conteudo;

  const Nota({required this.id, required this.titulo, required this.conteudo});

  // map relaciona cada chave String ao seu valor
  // dynamic permite valores de diferentes tipos no mapa
  // converter para Map facilita trasformar o objeto em json
  Map<String, dynamic> toMap() {
    return {'id': id, 'titulo': titulo, 'consteudo': conteudo};
  }

  factory Nota.fromMap(Map<String, dynamic> map) {
    return Nota(
      id: map['id'] as String,
      titulo: map['titulo'] as String,
      conteudo: map['consteudo'] as String,
    );
  }
}
