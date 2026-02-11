import 'package:flutter/material.dart';

final Map<String, Color> coresCategorias = {
  'Perfumes': Colors.purple.shade400,
  'Hidratantes': Colors.blue.shade400,
  'Sabonetes': Colors.cyan.shade400,
  'Maquiagens': Colors.pink.shade300,
  'Infantil': Colors.orange.shade300,
  'Cabelos': Colors.teal.shade400,
  'Corpo': Colors.green.shade400,
  'Presentes': Colors.red.shade300,
};

Color obterCorCategoria(String categoria) {
  return coresCategorias[categoria] ?? Colors.grey.shade400;
}