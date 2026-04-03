import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/models.dart';

class OccupancyBar extends StatelessWidget {
  final int current;
  final int max;

  const OccupancyBar({super.key, required this.current, required this.max});

  Color _barColor() {
    final pct = max == 0 ? 0.0 : current / max;
    if (pct > 0.8) return AppColors.statusCrowded;
    if (pct > 0.5) return AppColors.statusModerate;
    return AppColors.statusAvailable;
  }

  @override
  Widget build(BuildContext context) {
    final safeMax = max == 0 ? 1 : max;
    final pct = current / safeMax;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$current / $max people',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            Text(
              '${(pct * 100).round()}%',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _barColor(),
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct.clamp(0.0, 1.0),
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(_barColor()),
            minHeight: 10,
          ),
        ),
      ],
    );
  }
}

class StatusBadge extends StatelessWidget {
  final OccupancyStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case OccupancyStatus.available:
        color = AppColors.statusAvailable;
        label = 'Available';
        break;
      case OccupancyStatus.moderate:
        color = AppColors.statusModerate;
        label = 'Moderate';
        break;
      case OccupancyStatus.crowded:
        color = AppColors.statusCrowded;
        label = 'Crowded';
        break;
      case OccupancyStatus.full:
        color = AppColors.statusFull;
        label = 'Full';
        break;
      case OccupancyStatus.closed:
        color = AppColors.statusClosed;
        label = 'Closed';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class TimeSlotPicker extends StatefulWidget {
  final List<DateTime> slots;
  final List<DateTime> bookedSlots;
  final DateTime? initialSelected;
  final void Function(DateTime) onSelected;

  const TimeSlotPicker({
    super.key,
    required this.slots,
    required this.bookedSlots,
    required this.onSelected,
    this.initialSelected,
  });

  @override
  State<TimeSlotPicker> createState() => _TimeSlotPickerState();
}

class _TimeSlotPickerState extends State<TimeSlotPicker> {
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelected;
  }

  bool _isBooked(DateTime slot) {
    return widget.bookedSlots.any((b) =>
        b.year == slot.year &&
        b.month == slot.month &&
        b.day == slot.day &&
        b.hour == slot.hour &&
        b.minute == slot.minute);
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.slots.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (context, index) {
        final slot = widget.slots[index];
        final booked = _isBooked(slot);
        final selected = _selected != null &&
            _selected!.year == slot.year &&
            _selected!.month == slot.month &&
            _selected!.day == slot.day &&
            _selected!.hour == slot.hour &&
            _selected!.minute == slot.minute;

        final timeLabel =
            '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}';

        return InkWell(
          onTap: booked
              ? null
              : () {
                  setState(() => _selected = slot);
                  widget.onSelected(slot);
                },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : (booked ? Colors.transparent : Colors.grey.shade300),
                width: selected ? 2 : 1,
              ),
              color: booked ? Colors.grey.shade300 : Colors.white,
            ),
            child: Text(
              timeLabel,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: booked ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
        );
      },
    );
  }
}

