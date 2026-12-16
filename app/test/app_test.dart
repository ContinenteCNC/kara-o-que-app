import 'package:flutter_test/flutter_test.dart';
import 'package:kara_o_que/main.dart';

void main() {
  testWidgets('mostra a versão recebida do Rust', (tester) async {
    await tester.pumpWidget(const KaraOQueApp(version: '1.2.3'));
    expect(find.text('Rust 1.2.3'), findsOneWidget);
  });
}
