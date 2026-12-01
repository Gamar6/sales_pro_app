class WeeklyVisitPlanItem {
  final int id;
  final DateTime scheduledDate;
  final int? partnerId;
  final String partnerIdentifier;
  final String customerName;
  final String? priority;
  final String? task;
  final String status;

  const WeeklyVisitPlanItem({
    required this.id,
    required this.scheduledDate,
    required this.partnerId,
    this.partnerIdentifier = '',
    required this.customerName,
    required this.priority,
    required this.task,
    required this.status,
  });

  factory WeeklyVisitPlanItem.fromJson(Map<String, dynamic> json) {
    final id = _parseInt(json['id']);
    final scheduledDate = DateTime.tryParse(
      json['scheduled_date']?.toString() ?? '',
    );
    final customer = json['customer'];
    final partnerId = customer is Map ? _parseInt(customer['id']) : null;
    final customerName = customer is Map ? customer['name']?.toString() : null;
    final partnerIdentifier = customer is Map
        ? (customer['identifier']?.toString() ??
              customer['id']?.toString() ??
              '')
        : '';
    final status = json['status']?.toString();

    if (id == null ||
        scheduledDate == null ||
        customerName == null ||
        customerName.isEmpty ||
        !const ['Planned', 'Visited', 'Missed'].contains(status)) {
      throw const FormatException('Data jadwal kunjungan tidak valid.');
    }

    return WeeklyVisitPlanItem(
      id: id,
      scheduledDate: DateTime(
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
      ),
      partnerId: partnerId,
      partnerIdentifier: partnerIdentifier,
      customerName: customerName,
      priority: json['priority']?.toString(),
      task: json['task']?.toString(),
      status: status!,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
