import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/store_model.dart';
import 'juva_cafe_map.dart';

/// Step 2 — choose a JUVA café on a real map.
class CafeStep extends StatefulWidget {
  const CafeStep({
    super.key,
    required this.stores,
    required this.selected,
    required this.userLat,
    required this.userLng,
    required this.onSelect,
  });

  final List<StoreModel> stores;
  final StoreModel selected;
  final double userLat;
  final double userLng;
  final ValueChanged<StoreModel> onSelect;

  @override
  State<CafeStep> createState() => _CafeStepState();
}

class _CafeStepState extends State<CafeStep> {
  final GlobalKey<JuvaCafeMapState> _mapKey = GlobalKey<JuvaCafeMapState>();
  int _focusTick = 0;

  void _select(StoreModel store) {
    if (store.id != widget.selected.id) {
      HapticFeedback.selectionClick();
      widget.onSelect(store);
    } else {
      setState(() => _focusTick++);
    }
  }

  Future<void> _expandMap() async {
    HapticFeedback.lightImpact();
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close map',
      barrierColor: AppColors.dark.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, _, __) {
        return _ExpandedMapDialog(
          stores: widget.stores,
          selected: widget.selected,
          userLat: widget.userLat,
          userLng: widget.userLng,
          onSelect: widget.onSelect,
        );
      },
      transitionBuilder: (ctx, anim, _, child) {
        final curved =
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ranked = widget.stores;
    final nearest = ranked.first;
    final others = ranked.skip(1).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          AppStrings.fulfillmentHow,
          style: GoogleFonts.nunito(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Pick a JUVA café on the map — we’ll have your order ready there.',
          style: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        const _SectionLabel(AppStrings.nearestToYou),
        const SizedBox(height: 8),
        CafeCard(
          store: nearest,
          selected: nearest.id == widget.selected.id,
          onTap: () => _select(nearest),
        ),
        const SizedBox(height: 14),
        _MapFrame(
          height: 250,
          child: Stack(
            children: [
              Positioned.fill(
                child: JuvaCafeMap(
                  key: _mapKey,
                  stores: ranked,
                  selectedStoreId: widget.selected.id,
                  userLat: widget.userLat,
                  userLng: widget.userLng,
                  focusTick: _focusTick,
                  onStoreTap: _select,
                ),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: _RoundMapButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Recenter',
                  onTap: () => _mapKey.currentState?.recenterOnUser(),
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: _RoundMapButton(
                  icon: Icons.zoom_out_map_rounded,
                  tooltip: 'Overview',
                  onTap: () => _mapKey.currentState?.fitOverview(),
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _expandMap,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.brandRed,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
            icon: const Icon(Icons.open_in_full_rounded, size: 16),
            label: Text(
              AppStrings.expandMap,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 4),
          const _SectionLabel(AppStrings.otherNearby),
          const SizedBox(height: 8),
          for (final store in others) ...[
            CafeCard(
              store: store,
              selected: store.id == widget.selected.id,
              onTap: () => _select(store),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.nunito(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _MapFrame extends StatelessWidget {
  const _MapFrame({required this.child, required this.height});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppTheme.softShadowLight,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _RoundMapButton extends StatelessWidget {
  const _RoundMapButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.white,
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: AppColors.shadow,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: AppColors.brandRed),
          ),
        ),
      ),
    );
  }
}

/// Café list card matching the JUVA cream/white card style.
class CafeCard extends StatelessWidget {
  const CafeCard({
    super.key,
    required this.store,
    required this.selected,
    required this.onTap,
  });

  final StoreModel store;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final closed = !store.isOpen;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: closed ? 0.62 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.white
              : AppColors.white.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.brandRed : AppColors.divider,
            width: selected ? 1.8 : 1,
          ),
          boxShadow: selected ? AppTheme.softShadowLight : const [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Row(
                children: [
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name,
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          store.metaLabel,
                          style: GoogleFonts.nunito(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topLeft,
                          child: selected
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.check_rounded,
                                          size: 14,
                                          color: AppColors.brandRed),
                                      const SizedBox(width: 4),
                                      Text(
                                        AppStrings.useThisStore,
                                        style: GoogleFonts.nunito(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.brandRed,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundAlt,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          store.distanceLabel,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? AppColors.brandRed
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: store.isOpen
                              ? const Color(0xFFE3F3E6)
                              : const Color(0xFFF6E1E1),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          store.isOpen
                              ? AppStrings.openLabel
                              : AppStrings.closedLabel,
                          style: GoogleFonts.nunito(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: store.isOpen
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFFC62828),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpandedMapDialog extends StatefulWidget {
  const _ExpandedMapDialog({
    required this.stores,
    required this.selected,
    required this.userLat,
    required this.userLng,
    required this.onSelect,
  });

  final List<StoreModel> stores;
  final StoreModel selected;
  final double userLat;
  final double userLng;
  final ValueChanged<StoreModel> onSelect;

  @override
  State<_ExpandedMapDialog> createState() => _ExpandedMapDialogState();
}

class _ExpandedMapDialogState extends State<_ExpandedMapDialog> {
  late StoreModel _selected = widget.selected;
  final GlobalKey<JuvaCafeMapState> _mapKey = GlobalKey<JuvaCafeMapState>();

  void _select(StoreModel s) {
    HapticFeedback.selectionClick();
    setState(() => _selected = s);
    widget.onSelect(s);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Material(
            color: AppColors.cream,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppStrings.fulfillmentHow,
                          style: GoogleFonts.nunito(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                        color: AppColors.brandRed,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: JuvaCafeMap(
                          key: _mapKey,
                          stores: widget.stores,
                          selectedStoreId: _selected.id,
                          userLat: widget.userLat,
                          userLng: widget.userLng,
                          onStoreTap: _select,
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: _RoundMapButton(
                          icon: Icons.my_location_rounded,
                          tooltip: 'Recenter',
                          onTap: () =>
                              _mapKey.currentState?.recenterOnUser(),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        top: 12,
                        child: _RoundMapButton(
                          icon: Icons.zoom_out_map_rounded,
                          tooltip: 'Overview',
                          onTap: () => _mapKey.currentState?.fitOverview(),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    itemCount: widget.stores.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final s = widget.stores[i];
                      final sel = s.id == _selected.id;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.brandRed : AppColors.white,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color:
                                sel ? AppColors.brandRed : AppColors.divider,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () => _select(s),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.local_cafe_rounded,
                                    size: 15,
                                    color: sel
                                        ? Colors.white
                                        : AppColors.brandRed,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    s.name.replaceFirst('JUVA ', ''),
                                    style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: sel
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _selected.isOpen
                          ? () => Navigator.of(context).pop()
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brandRed,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        _selected.isOpen
                            ? '${AppStrings.confirm} · ${_selected.name}'
                            : AppStrings.storeClosedHint,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
