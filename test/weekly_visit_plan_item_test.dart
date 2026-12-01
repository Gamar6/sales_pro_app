import 'package:flutter_test/flutter_test.dart';
import 'package:sales_app/models/weekly_visit_plan_item.dart';

void main() {
  group('WeeklyVisitPlanItem', () {
    test('parses a published planner item', () {
      final item = WeeklyVisitPlanItem.fromJson({
        'id': 8,
        'scheduled_date': '2026-11-25',
        'customer': {'id': 123, 'name': 'Toko Contoh'},
        'priority': 'Tinggi',
        'task': 'Cek stok',
        'status': 'Planned',
      });

      expect(item.id, 8);
      expect(item.scheduledDate, DateTime(2026, 11, 25));
      expect(item.partnerId, 123);
      expect(item.partnerIdentifier, '123');
      expect(item.customerName, 'Toko Contoh');
      expect(item.priority, 'Tinggi');
      expect(item.task, 'Cek stok');
      expect(item.status, 'Planned');
    });

    test('parses a customer identifier not found by Odoo', () {
      final item = WeeklyVisitPlanItem.fromJson({
        'id': 9,
        'scheduled_date': '2026-11-25',
        'customer': {
          'id': null,
          'identifier': 'MISSING-123',
          'name': 'Nama Excel',
        },
        'status': 'Planned',
      });

      expect(item.partnerId, isNull);
      expect(item.partnerIdentifier, 'MISSING-123');
      expect(item.customerName, 'Nama Excel');
    });

    test('rejects a response missing its schedule status or customer', () {
      expect(
        () => WeeklyVisitPlanItem.fromJson({
          'id': 8,
          'scheduled_date': '2026-11-25',
          'customer': {'id': 123, 'name': 'Toko Contoh'},
          'status': 'Unknown',
        }),
        throwsFormatException,
      );
    });
  });
}
