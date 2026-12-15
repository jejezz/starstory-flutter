// 밤하늘 화면: 손가락으로 돌려 보고, 두 손가락으로 넓고 좁게 보고, 별자리를 눌러 고른다.
// 위치 권한이 없는 기본 관측 지점(서울)과 지금 시각으로 하늘을 계산한다.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_localizations.dart';
import 'sky_data.dart';
import 'sky_math.dart';
import 'sky_painter.dart';
import 'sky_scene.dart';
import 'sky_transform.dart';

class SkyScreen extends StatefulWidget {
  const SkyScreen({
    super.key,
    this.data,
    this.observer = Observer.seoul,
    this.clock = DateTime.now,
    this.autoRefresh = true,
  });

  /// 미리 읽은 하늘 데이터. 없으면 번들에서 읽는다 (테스트용).
  final SkyData? data;
  final Observer observer;

  /// 지금 시각. 테스트에서 고정한다.
  final DateTime Function() clock;

  /// 30초마다 시각을 새로 읽어 하늘을 돌린다. 테스트에서는 끈다.
  final bool autoRefresh;

  @override
  State<SkyScreen> createState() => _SkyScreenState();
}

class _SkyScreenState extends State<SkyScreen> {
  late final Future<SkyData> _data = widget.data != null ? SynchronousFuture(widget.data!) : SkyData.load();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.skyTitle)),
      backgroundColor: const Color(0xFF050A1A),
      body: FutureBuilder<SkyData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.skyLoadError, style: const TextStyle(color: Colors.white70)));
          }
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return SkyView(
            data: snapshot.data!,
            observer: widget.observer,
            clock: widget.clock,
            autoRefresh: widget.autoRefresh,
          );
        },
      ),
    );
  }
}

class SkyView extends StatefulWidget {
  const SkyView({
    super.key,
    required this.data,
    required this.observer,
    required this.clock,
    this.autoRefresh = true,
  });

  final SkyData data;
  final Observer observer;
  final DateTime Function() clock;
  final bool autoRefresh;

  @override
  State<SkyView> createState() => _SkyViewState();
}

class _SkyViewState extends State<SkyView> {
  static const _minFov = 20.0, _maxFov = 120.0;

  late DateTime _time = widget.clock();
  late final SkyScene _scene = SkyScene(data: widget.data, date: _time);
  Timer? _timer;

  // 처음에는 남쪽 하늘을 비스듬히 올려다본다.
  double _azimuth = 180;
  double _altitude = 40;
  double _fov = 90;
  double _fovAtStart = 90;
  int? _selected;
  Size _size = Size.zero;

  List<TextPainter> _labels = const [];
  List<TextPainter> _selectedLabels = const [];
  List<TextPainter> _directions = const [];
  Object? _labelKey;

  @override
  void initState() {
    super.initState();
    if (widget.autoRefresh) {
      _timer = Timer.periodic(const Duration(seconds: 30), (_) => setState(() => _time = widget.clock()));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _buildLabels();
  }

  void _buildLabels() {
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);
    final key = (locale, Theme.of(context).textTheme.bodyMedium?.fontFamily);
    if (key == _labelKey) return;
    _labelKey = key;
    final korean = locale.languageCode == 'ko';
    final base = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    TextPainter make(String text, TextStyle style) =>
        TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    const shadow = [Shadow(color: Colors.black, blurRadius: 4)];
    final normal = base.copyWith(fontSize: 12, color: const Color(0xCCDDE6FF), shadows: shadow);
    final strong = base.copyWith(fontSize: 17, color: const Color(0xFFFFC857), shadows: shadow, fontWeight: FontWeight.w700);
    final names = [for (final c in widget.data.constellations) korean ? c.koreanName : c.englishName];
    _labels = [for (final n in names) make(n, normal)];
    _selectedLabels = [for (final n in names) make(n, strong)];
    final direction = base.copyWith(fontSize: 15, color: Colors.white, shadows: shadow, fontWeight: FontWeight.w700);
    _directions = [
      for (final n in [l10n.skyDirectionNorth, l10n.skyDirectionEast, l10n.skyDirectionSouth, l10n.skyDirectionWest])
        make(n, direction),
    ];
  }

  void _onScaleStart(ScaleStartDetails details) => _fovAtStart = _fov;

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final dpp = SkyTransform(
      lstDegrees: 0,
      latitude: widget.observer.latitude,
      azimuth: _azimuth,
      altitude: _altitude,
      fov: _fov,
      size: _size,
    ).degreesPerPixel;
    setState(() {
      // 손가락을 따라 하늘이 끌려오도록 시야는 반대쪽으로 돈다.
      _azimuth = (_azimuth - details.focalPointDelta.dx * dpp) % 360.0;
      _altitude = (_altitude + details.focalPointDelta.dy * dpp).clamp(-10.0, 90.0);
      if (details.pointerCount >= 2) _fov = (_fovAtStart / details.scale).clamp(_minFov, _maxFov);
    });
  }

  void _onTapUp(TapUpDetails details) {
    final t = SkyTransform(
      lstDegrees: localSiderealDegrees(_time, widget.observer.longitude),
      latitude: widget.observer.latitude,
      azimuth: _azimuth,
      altitude: _altitude,
      fov: _fov,
      size: _size,
    );
    setState(() => _selected = _scene.hitTest(t, details.localPosition));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final place = l10n.skyPlaceSeoul;
    final when = DateFormat.MMMd(locale).add_Hm().format(_time.toLocal());
    final selected = _selected == null ? null : widget.data.constellations[_selected!];
    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            _size = constraints.biggest;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: _onScaleStart,
              onScaleUpdate: _onScaleUpdate,
              onTapUp: _onTapUp,
              child: CustomPaint(
                painter: SkyPainter(
                  scene: _scene,
                  time: _time,
                  observer: widget.observer,
                  azimuth: _azimuth,
                  altitude: _altitude,
                  fov: _fov,
                  constellationLabels: _labels,
                  selectedLabel: _selectedLabels,
                  directionLabels: _directions,
                  selected: _selected,
                ),
              ),
            );
          },
        ),
        Positioned(
          left: 16,
          top: 12,
          child: IgnorePointer(
            child: Text(
              l10n.skyObserverInfo(place, when),
              style: const TextStyle(color: Colors.white70, fontSize: 13, shadows: [Shadow(color: Colors.black, blurRadius: 4)]),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16 + MediaQuery.paddingOf(context).bottom,
          child: selected == null
              ? IgnorePointer(
                  child: Text(
                    l10n.skyHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white60, fontSize: 14, shadows: [Shadow(color: Colors.black, blurRadius: 4)]),
                  ),
                )
              : _ConstellationCard(
                  constellation: selected,
                  korean: Localizations.localeOf(context).languageCode == 'ko',
                  onClose: () => setState(() => _selected = null),
                ),
        ),
      ],
    );
  }
}

class _ConstellationCard extends StatelessWidget {
  const _ConstellationCard({required this.constellation, required this.korean, required this.onClose});

  final Constellation constellation;
  final bool korean;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = constellation;
    final subtitle = korean ? '${c.englishName} · ${c.id}' : c.id;
    return Card(
      color: const Color(0xEE141C3A),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    korean ? c.koreanName : c.englishName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: const Color(0xFFFFC857)),
                  ),
                  Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 13)),
                  const SizedBox(height: 8),
                  Text(l10n.skyStoryComingSoon, style: const TextStyle(color: Colors.white, fontSize: 15)),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.commonClose,
              color: Colors.white70,
              icon: const Icon(Icons.close_rounded),
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}
