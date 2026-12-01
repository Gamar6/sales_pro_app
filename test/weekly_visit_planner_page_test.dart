import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_app/models/weekly_visit_plan_item.dart';
import 'package:sales_app/screens/home/weekly_visit_planner_page.dart';
import 'package:sales_app/services/weekly_visit_planner_service.dart';

class _FakeWeeklyVisitPlannerService extends WeeklyVisitPlannerService {
  final List<DateTime> requestedWeeks = [];

  @override
  Future<List<WeeklyVisitPlanItem>> fetchWeek(DateTime date) async {
    requestedWeeks.add(date);
    return [
      WeeklyVisitPlanItem(
        id: 5,
        scheduledDate: date.add(const Duration(days: 1)),
        partnerId: 456,
        customerName: 'Toko Terjadwal',
        priority: 'Tinggi',
        task: 'Cek stok',
        status: 'Visited',
      ),
    ];
  }
}

void main() {
  testWidgets('loads the week, refreshes, and navigates to the next week', (
    tester,
  ) async {
    final service = _FakeWeeklyVisitPlannerService();
    await tester.pumpWidget(
      MaterialApp(home: WeeklyVisitPlannerPage(service: service)),
    );
    await tester.pumpAndSettle();

    expect(service.requestedWeeks, hasLength(1));
    expect(service.requestedWeeks.first.weekday, DateTime.monday);
    expect(find.text('Toko Terjadwal'), findsOneWidget);
    expect(find.text('Sudah dikunjungi'), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('weekly-planner-list')),
      const Offset(0, 450),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(service.requestedWeeks, hasLength(2));

    await tester.tap(find.byTooltip('Minggu berikutnya'));
    await tester.pumpAndSettle();
    expect(service.requestedWeeks, hasLength(3));
    expect(
      service.requestedWeeks.last.difference(service.requestedWeeks[1]),
      const Duration(days: 7),
    );
  });
}
