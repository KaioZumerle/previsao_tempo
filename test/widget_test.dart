import 'package:flutter_test/flutter_test.dart';
import 'package:previsao_tempo/main.dart';

void main() {
  testWidgets('Tela inicial mostra a busca', (tester) async {
    await tester.pumpWidget(const WeatherApp());
    expect(find.text('Previsão do Tempo'), findsOneWidget);
    expect(
      find.text('Pesquise uma cidade para ver a previsão do tempo.'),
      findsOneWidget,
    );
  });
}
