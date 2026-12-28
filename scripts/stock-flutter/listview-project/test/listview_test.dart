import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void measure(String name, int count, double height, double Function(int) row,
      {bool shrink = false}) {
    testWidgets(name, (tester) async {
      var calls = 0;
      final list = ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: count,
        shrinkWrap: shrink,
        itemBuilder: (_, index) {
          expect(index, calls);
          calls++;
          return SizedBox(height: row(index));
        },
      );
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: SizedBox(width: 300, height: height, child: list)),
      ));
      print('lazy $name: $calls');
    });
  }

  measure('fixed', 1000, 150, (_) => 50);
  measure('partial', 1000, 151, (_) => 50);
  measure('variable', 1000, 150, (i) => i.isEven ? 30 : 110);
  measure('tall', 1000, 150, (_) => 500);
  measure('short', 2, 150, (_) => 50);
  measure('empty', 0, 150, (_) => 50);
  measure('zero', 5, 150, (_) => 0);
  measure('shrink', 1000, 150, (_) => 50, shrink: true);
}
