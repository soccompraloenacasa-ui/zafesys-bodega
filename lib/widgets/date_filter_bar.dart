import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/helpers.dart';

class DateFilterBar extends StatelessWidget {
  const DateFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterChip(
              label: 'Hoy',
              isSelected: provider.dateFilter == DateFilter.today,
              onTap: () => provider.setDateFilter(DateFilter.today),
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Mañana',
              isSelected: provider.dateFilter == DateFilter.tomorrow,
              onTap: () => provider.setDateFilter(DateFilter.tomorrow),
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Semana',
              isSelected: provider.dateFilter == DateFilter.week,
              onTap: () => provider.setDateFilter(DateFilter.week),
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: provider.dateFilter == DateFilter.custom
                  ? Helpers.getDateRangeLabel(
                      provider.customStartDate,
                      provider.customEndDate,
                    )
                  : 'Calendario',
              icon: Icons.calendar_today,
              isSelected: provider.dateFilter == DateFilter.custom,
              onTap: () => _showDateRangePicker(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDateRangePicker(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final now = DateTime.now();

    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 30)),
      initialDateRange: DateTimeRange(
        start: provider.customStartDate,
        end: provider.customEndDate,
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: const Color(0xFFF97316),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      provider.setCustomDateRange(picked.start, picked.end);
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF97316)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF97316)
                : Colors.grey.shade400,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
