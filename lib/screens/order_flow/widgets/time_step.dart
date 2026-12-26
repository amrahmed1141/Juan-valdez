import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/store_model.dart';

/// Builds pickup slots every 15 minutes for the rest of today.
List<DateTime> buildPickupSlots({DateTime? from}) {
  final now = from ?? DateTime.now();
  final base = DateTime(now.year, now.month, now.day, now.hour, now.minute);
  final startMinute = ((base.minute ~/ 15) + 1) * 15;
  var cursor = base.add(Duration(minutes: startMinute - base.minute + 15));
  final endOfDay = DateTime(now.year, now.month, now.day, 23, 30);
  final slots = <DateTime>[];
  while (!cursor.isAfter(endOfDay) && slots.length < 12) {
    slots.add(cursor);
    cursor = cursor.add(const Duration(minutes: 15));
  }
  if (slots.isEmpty) {
    // Late night: offer tomorrow morning slots.
    var t = DateTime(now.year, now.month, now.day + 1, 8);
    for (var i = 0; i < 8; i++) {
      slots.add(t);
      t = t.add(const Duration(minutes: 30));
    }
  }
  return slots;
}

String formatSlotTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final suffix = t.hour >= 12 ? 'PM' : 'AM';
  return '$h:$m $suffix';
}

String formatSlotDay(DateTime t) {
  final now = DateTime.now();
  final sameDay =
      t.year == now.year && t.month == now.month && t.day == now.day;
  return sameDay ? 'Today' : 'Tomorrow';
}

/// Step 3 — Order Now vs Schedule Pickup.
class TimeStep extends StatelessWidget {
  const TimeStep({
    super.key,
    required this.store,
    required this.timeKind,
    required this.slots,
    required this.selectedSlotIndex,
    required this.onSelectNow,
    required this.onSelectSchedule,
    required this.onSelectSlot,
  });

  final StoreModel store;
  final TimeSlotKind timeKind;
  final List<DateTime> slots;
  final int? selectedSlotIndex;
  final VoidCallback onSelectNow;
  final VoidCallback onSelectSchedule;
  final ValueChanged<int> onSelectSlot;

  @override
  Widget build(BuildContext context) {
    final scheduled = timeKind == TimeSlotKind.scheduled;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          'When would you like it?',
          style: GoogleFonts.nunito(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Pickup at ${store.name}',
          style: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 18),
        _TimingCard(
          selected: !scheduled,
          icon: Icons.bolt_rounded,
          title: 'Order Now',
          subtitle: 'Ready in ~${store.readyInMinutes} min',
          badge: 'Fastest',
          onTap: () {
            HapticFeedback.selectionClick();
            onSelectNow();
          },
        ),
        const SizedBox(height: 12),
        _TimingCard(
          selected: scheduled,
          icon: Icons.schedule_rounded,
          title: 'Schedule Pickup',
          subtitle: scheduled && selectedSlotIndex != null
              ? '${formatSlotDay(slots[selectedSlotIndex!])} · ${formatSlotTime(slots[selectedSlotIndex!])}'
              : 'Choose a time that suits you',
          onTap: () {
            HapticFeedback.selectionClick();
            onSelectSchedule();
          },
          expanded: AnimatedSize(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: scheduled
                ? _SlotPicker(
                    slots: slots,
                    selectedIndex: selectedSlotIndex,
                    onSelect: onSelectSlot,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ),
      ],
    );
  }
}

class _TimingCard extends StatelessWidget {
  const _TimingCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.expanded,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;
  final Widget? expanded;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? AppColors.brandRed : AppColors.divider,
          width: selected ? 1.8 : 1,
        ),
        boxShadow: selected ? AppTheme.softShadowLight : const [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.brandRed
                            : AppColors.pastelCream,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        color: selected ? Colors.white : AppColors.brandRed,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  title,
                                  style: GoogleFonts.nunito(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (badge != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.cream,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    badge!,
                                    style: GoogleFonts.nunito(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandRed,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: Text(
                              subtitle,
                              key: ValueKey(subtitle),
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            selected ? AppColors.brandRed : Colors.transparent,
                        border: Border.all(
                          color: selected
                              ? AppColors.brandRed
                              : AppColors.storyBorderInactive,
                          width: 1.6,
                        ),
                      ),
                      child: selected
                          ? const Icon(Icons.check_rounded,
                              size: 15, color: Colors.white)
                          : null,
                    ),
                  ],
                ),
                if (expanded != null) expanded!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SlotPicker extends StatelessWidget {
  const _SlotPicker({
    required this.slots,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<DateTime> slots;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 12),
          Text(
            '${formatSlotDay(slots.first).toUpperCase()} · PICK A TIME',
            style: GoogleFonts.nunito(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < slots.length; i++)
                _SlotChip(
                  label: formatSlotTime(slots[i]),
                  selected: selectedIndex == i,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelect(i);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? AppColors.brandRed : AppColors.pastelCream,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: selected ? AppColors.brandRed : AppColors.divider,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
