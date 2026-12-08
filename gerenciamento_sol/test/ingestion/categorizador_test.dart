import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/ingestion/categorizador.dart';

void main() {
  group('categorizar', () {
    final casos = {
      'Desodorante Perfume Ilía Ser Feminino 50 ml': 'Perfumes',
      'Kaiak Sonar Desodorante Colônia Masculino 100 ml': 'Perfumes',
      'Body Splash Desodorante Colônia Tododia Flores 200 ml': 'Perfumes',
      'Desodorante Antitranspirante Roll-on Kaiak Masculino 75 ml': 'Corpo',
      'Refil Creme Desodorante Nutritivo para o Corpo Tododia Algodão 400 ml':
          'Corpo',
      'Desodorante Hidratante Corporal Perfumado Una Artisan': 'Corpo',
      'Sabonete em Barra Puro Vegetal Kaiak Masculino': 'Sabonetes',
      'Refil Shampoo Vapt Vupt 2 em 1 Natura Naturé 250 ml': 'Infantil',
      'Protetor Térmico Lumina 150 ml': 'Cabelos',
      'Refil Creme para Pentear Reparador Tododia Flor de Cereja e Abacate 180 ml':
          'Cabelos',
      'Batom Matte Faces 3,5g': 'Maquiagens',
      'Palette Multifuncional Una Celebrar 9 g': 'Maquiagens',
      'Gel Creme Antissinais 45+ Noite Firmeza e Radiância Chronos 40 g':
          'Rosto',
      'Presente Natura Ekos Sabonetes Sortidos (4 unidades)': 'Presentes',
      'Amostra Kaiak Ultra Feminino 3 un de 1 ml': 'Amostras',
      'CHRONOS AMO SABLIQ OLEOS 1G TE': 'Amostras',
      'Sacola de Presente Natura PP': 'Embalagens',
      'Produto Desconhecido': 'Outros',
    };
    casos.forEach((nome, esperada) {
      test(nome, () => expect(categorizar(nome), esperada));
    });

    test(
      '"una" só casa como palavra inteira: "Fortuna" não vira perfume',
      () {
        expect(categorizar('Fortuna Loção'), 'Outros');
      },
    );
  });

  test(
    'todo produto das fixtures cai numa categoria conhecida (nenhum "Outros")',
    () {
      final nomes = Directory('test/fixtures/emails')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.esperado.json'))
          .expand(
            (f) => (jsonDecode(f.readAsStringSync())['itens'] as List).map(
              (i) => i['nome'] as String,
            ),
          );
      final semCategoria = nomes
          .where((n) => categorizar(n) == categoriaOutros)
          .toList();
      expect(semCategoria, isEmpty);
      expect(categorias, containsAll({for (final n in nomes) categorizar(n)}));
    },
  );
}
