import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/store_model.dart';

/// Real interactive map (CartoDB Voyager tiles) with JUVA café pins.
class JuvaCafeMap extends StatefulWidget {
  const JuvaCafeMap({
    super.key,
    required this.stores,
    required this.selectedStoreId,
    required this.userLat,
    required this.userLng,
    required this.onStoreTap,
    this.focusTick = 0,
    this.interactive = true,
  });

  final List<StoreModel> stores;
  final String selectedStoreId;
  final double userLat;
  final double userLng;
  final ValueChanged<StoreModel> onStoreTap;

  /// Increment to re-focus the camera on the selected café.
  final int focusTick;
  final bool interactive;

  @override
  State<JuvaCafeMap> createState() => JuvaCafeMapState();
}

class JuvaCafeMapState extends State<JuvaCafeMap>
    with TickerProviderStateMixin {
  final MapController _map = MapController();
  AnimationController? _cameraAnim;
  bool _ready = false;
  Timer? _veilTimer;
  bool _showVeil = true;

  /// Warm, map-like backdrop shown before tiles arrive.
  static const Color mapBackdrop = Color(0xFFEDE6DA);

  @override
  void initState() {
    super.initState();
    // Safety: never leave the veil covering the map if onMapReady is late.
    _veilTimer = Timer(const Duration(milliseconds: 1400), _hideVeil);
  }

  @override
  void dispose() {
    _veilTimer?.cancel();
    _cameraAnim?.dispose();
    _map.dispose();
    super.dispose();
  }

  void _hideVeil() {
    if (!mounted || !_showVeil) return;
    setState(() => _showVeil = false);
  }

  @override
  void didUpdateWidget(covariant JuvaCafeMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ready) return;
    if (widget.selectedStoreId != oldWidget.selectedStoreId ||
        widget.focusTick != oldWidget.focusTick) {
      focusSelected();
    }
  }

  StoreModel? get _selected {
    for (final s in widget.stores) {
      if (s.id == widget.selectedStoreId) return s;
    }
    return widget.stores.isEmpty ? null : widget.stores.first;
  }

  void _onMapReady() {
    if (!mounted) return;
    _ready = true;
    fitOverview();
    Future<void>.delayed(const Duration(milliseconds: 650), _hideVeil);
  }

  /// Shows the user + the Cairo cafés (Alexandria stays off-screen until picked).
  void fitOverview() {
    if (!_ready) return;
    final cairo = widget.stores
        .where((s) => s.longitude > 30.5)
        .map((s) => LatLng(s.latitude, s.longitude));
    final points = <LatLng>[
      LatLng(widget.userLat, widget.userLng),
      ...cairo,
    ];
    if (points.length < 2) {
      _animateTo(points.first, 12.5);
      return;
    }
    final camera = CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(points),
      padding: const EdgeInsets.fromLTRB(44, 56, 44, 44),
      maxZoom: 13,
    ).fit(_map.camera);
    _animateTo(camera.center, camera.zoom);
  }

  void focusSelected() {
    final s = _selected;
    if (s == null || !_ready) return;
    _animateTo(LatLng(s.latitude, s.longitude), 14.2);
  }

  void recenterOnUser() {
    if (!_ready) return;
    _animateTo(LatLng(widget.userLat, widget.userLng), 13.2);
  }

  void _animateTo(LatLng dest, double zoom) {
    _cameraAnim?.dispose();
    final cam = _map.camera;
    final latTween = Tween<double>(begin: cam.center.latitude, end: dest.latitude);
    final lngTween =
        Tween<double>(begin: cam.center.longitude, end: dest.longitude);
    final zoomTween = Tween<double>(begin: cam.zoom, end: zoom);
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _cameraAnim = controller;
    final curve = CurvedAnimation(parent: controller, curve: Curves.easeInOutCubic);
    controller.addListener(() {
      if (!mounted) return;
      _map.move(
        LatLng(latTween.evaluate(curve), lngTween.evaluate(curve)),
        zoomTween.evaluate(curve),
      );
    });
    controller.forward();
  }

  List<Marker> _markers() {
    return [
      Marker(
        point: LatLng(widget.userLat, widget.userLng),
        width: 26,
        height: 26,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2F80ED),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2F80ED).withValues(alpha: 0.35),
                blurRadius: 10,
                spreadRadius: 3,
              ),
            ],
          ),
        ),
      ),
      ...widget.stores.map((store) {
        final selected = store.id == widget.selectedStoreId;
        return Marker(
          point: LatLng(store.latitude, store.longitude),
          width: 140,
          height: 92,
          alignment: Alignment.center,
          child: _CafePin(
            store: store,
            selected: selected,
            onTap: () => widget.onStoreTap(store),
          ),
        );
      }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: mapBackdrop,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: LatLng(30.03, 31.25),
              initialZoom: 10.6,
              maxZoom: 18,
              minZoom: 4,
              onMapReady: _onMapReady,
              backgroundColor: mapBackdrop,
              interactionOptions: InteractionOptions(
                flags: widget.interactive
                    ? InteractiveFlag.all & ~InteractiveFlag.rotate
                    : InteractiveFlag.none,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
                fallbackUrl: 'https://tile.openstreetmap.de/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.juva.coffee.demo',
                retinaMode: false,
                maxNativeZoom: 19,
              ),
              MarkerLayer(markers: _markers()),
              RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                showFlutterMapAttribution: false,
                attributions: const [
                  TextSourceAttribution('© OpenStreetMap · © CARTO'),
                ],
              ),
            ],
          ),
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _showVeil ? 1 : 0,
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOut,
              child: const ColoredBox(color: mapBackdrop),
            ),
          ),
        ],
      ),
    );
  }
}

class _CafePin extends StatefulWidget {
  const _CafePin({
    required this.store,
    required this.selected,
    required this.onTap,
  });

  final StoreModel store;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_CafePin> createState() => _CafePinState();
}

class _CafePinState extends State<_CafePin>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.selected) _pulse.repeat();
  }

  @override
  void didUpdateWidget(covariant _CafePin oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!widget.selected && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final open = widget.store.isOpen;
    final color = !open
        ? AppColors.taupe
        : (selected ? AppColors.brandRed : AppColors.brandSecondary);
    final size = selected ? 38.0 : 28.0;
    final shortName = widget.store.name.replaceFirst('JUVA ', '');

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: selected ? 1 : 0,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              offset: selected ? Offset.zero : const Offset(0, 0.4),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.brandRed,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.dark.withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  shortName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            width: 56,
            height: 46,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (selected)
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, _) {
                      final t = _pulse.value;
                      return Container(
                        width: 30 + t * 26,
                        height: 30 + t * 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withValues(alpha: 0.28 * (1 - t)),
                          border: Border.all(
                            color: color.withValues(alpha: 0.45 * (1 - t)),
                            width: 1.5,
                          ),
                        ),
                      );
                    },
                  ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: selected ? 3 : 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.dark.withValues(alpha: 0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.local_cafe_rounded,
                    size: selected ? 19 : 14,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
