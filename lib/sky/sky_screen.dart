// 밤하늘 화면: 손가락으로 돌려 보고, 두 손가락으로 넓고 좁게 보고, 별자리를 눌러 고른다.
// 위치 권한이 없는 기본 관측 지점(서울)과 지금 시각으로 하늘을 계산한다.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerScrollEvent, PointerSignalEvent;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show KeyDownEvent, KeyRepeatEvent, LogicalKeyboardKey;
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_localizations.dart';
import '../stories/story.dart';
import '../stories/story_repository.dart';
import '../stories/story_screen.dart';
import '../theme/app_theme.dart';
import '../window/title_bar_style.dart';
import 'constellation_art.dart';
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
    this.placeName,
    this.showLocalTime = true,
    this.clock = DateTime.now,
    this.autoRefresh = true,
    this.repository,
  });

  /// 이야기를 읽어 오는 곳. 테스트에서 바꾼다.
  final StoryRepository? repository;

  /// 미리 읽은 하늘 데이터. 없으면 번들에서 읽는다 (테스트용).
  final SkyData? data;
  final Observer observer;

  /// 화면에 적는 장소 이름. 없으면 서울.
  final String? placeName;

  /// 장소의 현지 시각을 함께 적을지(일광절약시간이 있는 곳은 끈다).
  final bool showLocalTime;

  /// 지금 시각. 테스트에서 고정한다.
  final DateTime Function() clock;

  /// 30초마다 시각을 새로 읽어 하늘을 돌린다. 테스트에서는 끈다.
  final bool autoRefresh;

  @override
  State<SkyScreen> createState() => _SkyScreenState();
}

class _SkyScreenState extends State<SkyScreen> {
  late final Future<SkyData> _data = widget.data != null ? SynchronousFuture(widget.data!) : SkyData.load();
  final _repositories = <String, StoryRepository>{};
  final _storyLists = <String, Future<Map<String, List<StoryMeta>>>>{};

  /// 화면 언어의 이야기를 읽는 곳.
  StoryRepository _repositoryFor(String lang) =>
      widget.repository ?? (_repositories[lang] ??= StoryRepository(language: lang));

  /// 별자리별 이야기 목록(화면 언어). 읽지 못해도 하늘은 보이도록 오류는 빈 목록으로 둔다.
  Future<Map<String, List<StoryMeta>>> _storiesFor(String lang) =>
      _storyLists[lang] ??= _repositoryFor(lang)
          .index()
          .then(StoryRepository.byConstellation, onError: (_) => <String, List<StoryMeta>>{});

  static const _background = Color(0xFF050A1A);
  late ThemeData _appTheme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _appTheme = Theme.of(context);
    _paintTitleBar();
  }

  @override
  void dispose() {
    unawaited(applyTitleBarStyle(_appTheme));
    super.dispose();
  }

  /// 이 화면은 테마와 상관없이 어두우므로 제목 표시줄도 같은 색으로 잇는다 (conventions/title-bar.md §1).
  void _paintTitleBar() => unawaited(applyTitleBarStyle(AppTheme.dark(), background: _background));

  /// 이야기 화면은 앱 테마로 그리므로 열려 있는 동안 제목 표시줄도 앱 테마로 둔다.
  Future<void> _pushOverSky(Route<void> route) async {
    final navigator = Navigator.of(context);
    unawaited(applyTitleBarStyle(_appTheme));
    await navigator.push(route);
    if (mounted) _paintTitleBar();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.skyTitle)),
      backgroundColor: _background,
      body: FutureBuilder<SkyData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(l10n.skyLoadError, style: const TextStyle(color: Colors.white70)),
            );
          }
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data!;
          return FutureBuilder<Map<String, List<StoryMeta>>>(
            future: _storiesFor(lang),
            builder: (context, stories) => SkyView(
              data: data,
              observer: widget.observer,
              placeName: widget.placeName,
              showLocalTime: widget.showLocalTime,
              clock: widget.clock,
              autoRefresh: widget.autoRefresh,
              stories: stories.data ?? const {},
              onOpenStory: (meta) => _pushOverSky(
                MaterialPageRoute<void>(
                  builder: (_) => StoryScreen(
                    meta: meta,
                    data: data,
                    repository: _repositoryFor(lang),
                    observer: Observer.seoul, // 이야기 속 하늘은 서울 기준
                    clock: widget.clock,
                    autoRefresh: widget.autoRefresh,
                  ),
                ),
              ),
            ),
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
    this.placeName,
    this.showLocalTime = true,
    required this.clock,
    this.autoRefresh = true,
    this.focus,
    this.time,
    this.showBelowHorizon = false,
    this.stories = const {},
    this.onOpenStory,
  });

  final SkyData data;
  final Observer observer;
  final String? placeName;
  final bool showLocalTime;
  final DateTime Function() clock;
  final bool autoRefresh;

  /// 하늘을 그릴 시각(UTC). 주어지면 지금 시각 대신 이 시각을 쓴다 (이야기가 정한 때).
  final DateTime? time;

  /// 이야기 장면이 비추는 곳. 주어지면 별자리 선택 대신 이 곳을 강조하고 시야가 그리로 움직인다.
  final SkyFocus? focus;

  /// 지평선 아래도 그린다 (이야기 화면).
  final bool showBelowHorizon;

  /// 별자리(IAU 약호)별 이야기. 선택한 별자리 카드에 이야기 열기 단추가 붙는다.
  final Map<String, List<StoryMeta>> stories;
  final ValueChanged<StoryMeta>? onOpenStory;

  @override
  State<SkyView> createState() => _SkyViewState();
}

class _SkyViewState extends State<SkyView> with TickerProviderStateMixin {
  static const _minFov = 20.0, _maxFov = 120.0;

  late DateTime _time = widget.time ?? widget.clock();
  late final SkyScene _scene = SkyScene(data: widget.data, date: _time);
  Timer? _timer;
  late final AnimationController _move = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  // 처음에는 남쪽 하늘을 비스듬히 올려다본다.
  /// 처음에는 적도 쪽(황도가 지나는 하늘)을 본다: 북반구는 남쪽, 남반구는 북쪽.
  late double _azimuth = widget.observer.latitude < 0 ? 0 : 180;
  double _altitude = 40;
  double _fov = 90;
  double _fovAtStart = 90;
  int? _selected;

  /// 별자리 그림 모음(비동기로 읽는다)과, 그림이 서서히 나타나게 하는 애니메이션.
  ArtLibrary? _art;
  late final AnimationController _artFade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  List<String> _artIds = const [];
  Size _size = Size.zero;

  List<TextPainter> _labels = const [];
  List<TextPainter> _selectedLabels = const [];
  List<TextPainter> _directions = const [];
  Object? _labelKey;

  @override
  void initState() {
    if (showConstellationArt) _loadArt();
    super.initState();
    _initView();
  }

  void _loadArt() {
    _art = ArtLibrary.loaded;
    if (_art != null) _artFade.forward(from: 0);
    ArtLibrary.load().then((lib) {
      if (_art != null) return;
      if (!mounted) return;
      setState(() => _art = lib);
      _artFade.forward(from: 0);
    }, onError: (Object _) {});
  }

  void _initView() {
    if (widget.focus != null) {
      final v = _viewFor(widget.focus!);
      _azimuth = v.azimuth;
      _altitude = v.altitude;
      _fov = v.fov;
    }
    if (widget.autoRefresh) {
      _timer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => setState(() => _time = widget.time ?? widget.clock()),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _move.dispose();
    _artFade.dispose();
    super.dispose();
  }

  FocusView _viewFor(SkyFocus focus) => _scene.focusView(
    focus,
    lstDegrees: localSiderealDegrees(_time, widget.observer.longitude),
    latitude: widget.observer.latitude,
  );

  @override
  void didUpdateWidget(SkyView old) {
    super.didUpdateWidget(old);
    final timeChanged = widget.time != null && widget.time != old.time;
    if (timeChanged) {
      _move.stop();
      _time = widget.time!;
    }
    final focus = widget.focus;
    if (focus == null || (focus == old.focus && !timeChanged)) return;
    if (timeChanged) {
      // 하늘의 날짜가 바뀌면 별이 한꺼번에 움직이므로, 시야도 날아가지 않고 바로 옮긴다.
      final v = _viewFor(focus);
      _azimuth = v.azimuth;
      _altitude = v.altitude;
      _fov = v.fov;
    } else {
      _flyTo(_viewFor(focus));
    }
  }

  /// 지금 시야에서 [target] 으로 부드럽게 옮긴다. 방위는 가까운 쪽으로 돈다.
  void _flyTo(FocusView target) {
    final az0 = _azimuth, alt0 = _altitude, fov0 = _fov;
    final dAz = ((target.azimuth - az0 + 540) % 360) - 180;
    final curve = CurvedAnimation(parent: _move, curve: Curves.easeInOut);
    void tick() => setState(() {
      final t = curve.value;
      _azimuth = (az0 + dAz * t) % 360.0;
      _altitude = alt0 + (target.altitude - alt0) * t;
      _fov = fov0 + (target.fov - fov0) * t;
    });
    curve.addListener(tick);
    _move.forward(from: 0).whenComplete(() {
      curve.removeListener(tick);
      curve.dispose();
    });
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
    TextPainter make(String text, TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    const shadow = [Shadow(color: Colors.black, blurRadius: 4)];
    final normal = base.copyWith(fontSize: 12, color: const Color(0xCCDDE6FF), shadows: shadow);
    final strong = base.copyWith(
      fontSize: 17,
      color: const Color(0xFFFFC857),
      shadows: shadow,
      fontWeight: FontWeight.w700,
    );
    final names = [for (final c in widget.data.constellations) korean ? c.koreanName : c.englishName];
    _labels = [for (final n in names) make(n, normal)];
    _selectedLabels = [for (final n in names) make(n, strong)];
    final direction = base.copyWith(fontSize: 15, color: Colors.white, shadows: shadow, fontWeight: FontWeight.w700);
    _directions = [
      for (final n in [l10n.skyDirectionNorth, l10n.skyDirectionEast, l10n.skyDirectionSouth, l10n.skyDirectionWest])
        make(n, direction),
    ];
  }

  void _onScaleStart(ScaleStartDetails details) {
    _move.stop(); // 손가락이 닿으면 자동 이동을 멈춘다.
    _fovAtStart = _fov;
  }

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

  /// 마우스 휠: 위로 굴리면 확대(시야각 감소), 아래로 굴리면 축소.
  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    _move.stop();
    setState(() => _fov = (_fov * (event.scrollDelta.dy > 0 ? 1.1 : 1 / 1.1)).clamp(_minFov, _maxFov));
  }

  /// 키보드: 방향키로 시야를 돌리고, + / - 로 확대·축소한다.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    // 이야기 화면에서는 좌우 방향키가 장면 넘기기이므로 시야 조작 키는 받지 않는다.
    if (widget.focus != null) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final step = _fov * 0.08;
    setState(() {
      if (key == LogicalKeyboardKey.arrowLeft) {
        _azimuth = (_azimuth - step) % 360.0;
      } else if (key == LogicalKeyboardKey.arrowRight) {
        _azimuth = (_azimuth + step) % 360.0;
      } else if (key == LogicalKeyboardKey.arrowUp) {
        _altitude = (_altitude + step).clamp(-10.0, 90.0);
      } else if (key == LogicalKeyboardKey.arrowDown) {
        _altitude = (_altitude - step).clamp(-10.0, 90.0);
      } else if (key == LogicalKeyboardKey.equal ||
          key == LogicalKeyboardKey.add ||
          key == LogicalKeyboardKey.numpadAdd) {
        _fov = (_fov / 1.15).clamp(_minFov, _maxFov);
      } else if (key == LogicalKeyboardKey.minus || key == LogicalKeyboardKey.numpadSubtract) {
        _fov = (_fov * 1.15).clamp(_minFov, _maxFov);
      } else {
        return;
      }
      _move.stop();
    });
    return KeyEventResult.handled;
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
    if (widget.focus != null) return; // 이야기 장면에서는 고르지 않는다.
    setState(() => _selected = _scene.hitTest(t, details.localPosition));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final place = widget.placeName ?? l10n.skyPlaceSeoul;
    // 현지 시각은 일광절약시간이 없는 곳만 적는다. 그 밖에는 날짜만.
    final shown = widget.showLocalTime
        ? _time.toUtc().add(Duration(minutes: (widget.observer.utcOffsetHours * 60).round()))
        : _time.toUtc();
    final when = widget.showLocalTime
        ? DateFormat.MMMd(locale).add_Hm().format(shown)
        : DateFormat.MMMd(locale).format(shown);
    final storyMode = widget.focus != null;
    final selected = _selected == null || storyMode ? null : widget.data.constellations[_selected!];
    final highlighted = storyMode
        ? {for (final id in widget.focus!.constellations) ?_scene.constellationIndexById[id]}
        : {?_selected};
    // 그림을 보여 줄 별자리: 이야기 장면의 별자리들, 또는 눌러서 고른 별자리.
    final artIds = [for (final i in highlighted) widget.data.constellations[i].id];
    final artChanged = !listEquals(artIds, _artIds);
    if (artChanged) {
      _artIds = artIds;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _artFade.forward(from: 0);
      });
    }
    final marked = storyMode ? [for (final hip in widget.focus!.stars) ?_scene.starIndexByHip[hip]] : const <int>[];
    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            _size = constraints.biggest;
            return Focus(
              autofocus: true,
              onKeyEvent: _onKey,
              child: Listener(
                onPointerSignal: _onPointerSignal,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onScaleStart: _onScaleStart,
                  onScaleUpdate: _onScaleUpdate,
                  onTapUp: _onTapUp,
                  child: AnimatedBuilder(
                    animation: _artFade,
                    builder: (context, _) => CustomPaint(
                      painter: SkyPainter(
                        art: _art,
                        artIds: artIds,
                        artAlpha: artChanged ? 0 : Curves.easeOut.transform(_artFade.value),
                        scene: _scene,
                        time: _time,
                        observer: widget.observer,
                        azimuth: _azimuth,
                        altitude: _altitude,
                        fov: _fov,
                        constellationLabels: _labels,
                        selectedLabel: _selectedLabels,
                        directionLabels: _directions,
                        highlighted: highlighted,
                        markedStars: marked,
                        showBelowHorizon: widget.showBelowHorizon,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (!storyMode)
          Positioned(
            left: 16,
            top: 12,
            child: IgnorePointer(
              child: Text(
                l10n.skyObserverInfo(place, when),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                ),
              ),
            ),
          ),
        if (!storyMode)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: selected == null
                ? IgnorePointer(
                    child: Text(
                      l10n.skyHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                        shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                      ),
                    ),
                  )
                : _ConstellationCard(
                    constellation: selected,
                    stories: widget.stories[selected.id] ?? const [],
                    onOpenStory: widget.onOpenStory,
                    korean: Localizations.localeOf(context).languageCode == 'ko',
                    onClose: () => setState(() => _selected = null),
                  ),
          ),
      ],
    );
  }
}

class _ConstellationCard extends StatelessWidget {
  const _ConstellationCard({
    required this.constellation,
    required this.korean,
    required this.onClose,
    this.stories = const [],
    this.onOpenStory,
  });

  final Constellation constellation;
  final bool korean;
  final List<StoryMeta> stories;
  final ValueChanged<StoryMeta>? onOpenStory;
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
                  if (stories.isEmpty)
                    Text(l10n.skyStoryComingSoon, style: const TextStyle(color: Colors.white, fontSize: 15))
                  else
                    for (final story in stories)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: FilledButton.tonalIcon(
                          onPressed: onOpenStory == null ? null : () => onOpenStory!(story),
                          icon: const Icon(Icons.menu_book_rounded),
                          label: Text(
                            '${l10n.storyRead} · ${story.title.split(' — ').first}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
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
