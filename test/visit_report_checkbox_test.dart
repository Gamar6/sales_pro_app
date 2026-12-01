import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_app/screens/home/report.dart';

void main() {
  testWidgets('shows invoice exchange and billing activity checkboxes', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: VisitFormPage(
          outletName: 'Toko Tes',
          storeType: 'field',
          storeId: 1,
        ),
      ),
    );

    final tukarFaktur = find.text('Tukar Faktur');
    final tagihan = find.text('Tagihan');
    await tester.ensureVisible(tukarFaktur);
    await tester.ensureVisible(tagihan);
    await tester.pumpAndSettle();

    expect(tukarFaktur, findsOneWidget);
    expect(tagihan, findsOneWidget);

    await tester.tap(tukarFaktur);
    await tester.tap(tagihan);
    await tester.pump();

    final checkedBoxes = tester
        .widgetList<Checkbox>(find.byType(Checkbox))
        .where((checkbox) => checkbox.value == true);
    expect(checkedBoxes, hasLength(2));
  });
}
