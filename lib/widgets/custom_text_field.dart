import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxlines; // quantidade de linhas o campo pode exibir

  const CustomTextField({
    super.key,
    required this.label,
    required this.controller,
    this.maxlines = 1
  });

  @override
  Widget build(BuildContext context) {
    // TextFied desenha um campo editavel na interface
    return TextField(
      controller: controller, // conectar com o campo controller
      maxLines: maxlines, // aplica a quantidade de linhas
      decoration: InputDecoration(
        labelText: label, // mostra o nome do campo
        border: const OutlineInputBorder(), // bordas
      ),
    );
  }
}
