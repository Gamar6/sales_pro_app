import 'package:flutter/material.dart';

import '../../models/weekly_visit_plan_item.dart';
import '../../services/weekly_visit_planner_service.dart';
import '../../widgets/async_state_widgets.dart';

class WeeklyVisitPlannerPage extends StatefulWidget {
  final WeeklyVisitPlannerService service;

  const WeeklyVisitPlannerPage({
    super.key,
    this.service = const WeeklyVisitPlannerService(),
  });

  @override
  State<WeeklyVisitPlannerPage> createState() => _WeeklyVisitPlannerPageState();
}

class _WeeklyVisitPlannerPageState extends State<WeeklyVisitPlannerPage> {
  static const _weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  late DateTime _weekStart;
  List<WeeklyVisitPlanItem> _items = [];
  bool _isLoading = true;
  String? _error;
  int _requestGeneration = 0;

  @override
  void initState() {
    super.initState();
    _weekStart = _monday(DateTime.now());
    _loadWeek();
  }

  Future<void> _loadWeek() async {
    final requestGeneration = ++_requestGeneration;
    setState(() {
      _isLoading = _items.isEmpty;
      _error = null;
    });

    try {
      final items = await widget.service.fetchWeek(_weekStart);
      if (!mounted || requestGeneration != _requestGeneration) return;
      items.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || requestGeneration != _requestGeneration) return;
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  void _moveWeek(int offset) {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: offset * 7));
      _items = [];
      _isLoading = true;
    });
    _loadWeek();
  }

  DateTime _monday(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  String _dateLabel(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  String _weekLabel() {
    final weekEnd = _weekStart.add(const Duration(days: 6));
    if (_weekStart.month == weekEnd.month) {
      return '${_weekStart.day}–${weekEnd.day} ${_months[weekEnd.month - 1]} ${weekEnd.year}';
    }
    return '${_weekStart.day} ${_months[_weekStart.month - 1]} – '
        '${weekEnd.day} ${_months[weekEnd.month - 1]} ${weekEnd.year}';
  }

  List<WeeklyVisitPlanItem> _itemsForDate(DateTime date) => _items
      .where(
        (item) =>
            item.scheduledDate.year == date.year &&
            item.scheduledDate.month == date.month &&
            item.scheduledDate.day == date.day,
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFF),
      appBar: AppBar(
        title: const Text(
          'Planner Kunjungan',
          style: TextStyle(
            color: Color(0xFF003F87),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF6FAFF),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Refresh jadwal',
            onPressed: _loadWeek,
            icon: const Icon(Icons.refresh, color: Color(0xFF003F87)),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadWeek,
        child: ListView(
          key: const ValueKey('weekly-planner-list'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _buildWeekNavigation(),
            if (_error != null) ...[
              const SizedBox(height: 12),
              AppErrorState(
                title: 'Gagal memuat jadwal',
                message: _error!,
                onRetry: _loadWeek,
              ),
            ],
            if (_isLoading && _items.isEmpty) ...[
              const SizedBox(height: 20),
              const Center(child: CircularProgressIndicator()),
            ] else ...[
              for (var index = 0; index < 7; index++)
                _buildDaySection(_weekStart.add(Duration(days: index)), index),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWeekNavigation() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFC2C6D4)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Minggu sebelumnya',
            onPressed: () => _moveWeek(-1),
            icon: const Icon(Icons.chevron_left, color: Color(0xFF003F87)),
          ),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'MINGGU SENIN–MINGGU',
                  style: TextStyle(
                    color: Color(0xFF657184),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _weekLabel(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF003F87),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Minggu berikutnya',
            onPressed: () => _moveWeek(1),
            icon: const Icon(Icons.chevron_right, color: Color(0xFF003F87)),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySection(DateTime date, int dayIndex) {
    final dayItems = _itemsForDate(date);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFC2C6D4)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_weekdays[dayIndex]}, ${_dateLabel(date)}',
                    style: const TextStyle(
                      color: Color(0xFF003F87),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${dayItems.length} jadwal',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF657184),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (dayItems.isEmpty)
              const Text(
                'Tidak ada jadwal kunjungan.',
                style: TextStyle(color: Color(0xFF657184), fontSize: 12),
              )
            else
              for (final item in dayItems) _buildVisitCard(item),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitCard(WeeklyVisitPlanItem item) {
    final (label, color, background) = switch (item.status) {
      'Visited' => (
        'Sudah dikunjungi',
        const Color(0xFF166534),
        const Color(0xFFDCFCE7),
      ),
      'Missed' => (
        'Terlewat',
        const Color(0xFFB91C1C),
        const Color(0xFFFEE2E2),
      ),
      _ => ('Direncanakan', const Color(0xFF1D4ED8), const Color(0xFFDBEAFE)),
    };

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.storefront, size: 19, color: Color(0xFF003F87)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.customerName,
                  style: const TextStyle(
                    color: Color(0xFF141D23),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'ID Pelanggan: ${item.partnerIdentifier.isEmpty ? "Tidak tersedia" : item.partnerIdentifier}',
            style: const TextStyle(fontSize: 12, color: Color(0xFF657184)),
          ),
          if (item.priority?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Prioritas: ${item.priority}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF424752)),
              ),
            ),
          if (item.task?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Tugas: ${item.task}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF424752)),
              ),
            ),
        ],
      ),
    );
  }
}
