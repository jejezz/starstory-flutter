// 이야기 읽기 화면: 위는 장면이 가리키는 하늘, 아래는 장면 글.
// 장면을 넘기면 하늘이 그 장면의 별자리로 부드럽게 움직이고 해당 별에 고리가 생긴다.
// 마지막 쪽은 부모님을 위한 칸이다(낭독 대상이 아니다).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_localizations.dart';
import '../sky/sky_data.dart';
import '../sky/sky_math.dart';
import '../sky/sky_scene.dart';
import '../sky/sky_screen.dart';
import 'story.dart';
import 'story_repository.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({
    super.key,
    required this.meta,
    required this.data,
    this.repository,
    this.story,
    this.observer = Observer.seoul,
    this.clock = DateTime.now,
    this.autoRefresh = true,
  });

  final StoryMeta meta;
  final SkyData data;

  /// 이야기를 읽어 오는 곳. [story] 를 직접 주면 쓰지 않는다 (테스트용).
  final StoryRepository? repository;
  final Story? story;
  final Observer observer;
  final DateTime Function() clock;
  final bool autoRefresh;

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  late final Future<Story> _story =
      widget.story != null ? SynchronousFuture(widget.story!) : (widget.repository ?? StoryRepository()).load(widget.meta);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.meta.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: FutureBuilder<Story>(
        future: _story,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text(l10n.storyLoadError));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return _StoryReader(
            story: snapshot.data!,
            data: widget.data,
            observer: widget.observer,
            clock: widget.clock,
            autoRefresh: widget.autoRefresh,
          );
        },
      ),
    );
  }
}

class _StoryReader extends StatefulWidget {
  const _StoryReader({
    required this.story,
    required this.data,
    required this.observer,
    required this.clock,
    required this.autoRefresh,
  });

  final Story story;
  final SkyData data;
  final Observer observer;
  final DateTime Function() clock;
  final bool autoRefresh;

  @override
  State<_StoryReader> createState() => _StoryReaderState();
}

class _StoryReaderState extends State<_StoryReader> {
  final _pages = PageController();
  int _page = 0;

  Story get _story => widget.story;
  int get _pageCount => _story.scenes.length + 1; // 장면들 + 부모님 칸
  bool get _isParentsPage => _page >= _story.scenes.length;
  StoryScene get _scene => _story.scenes[_isParentsPage ? _story.scenes.length - 1 : _page];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) => _pages.animateToPage(
        page.clamp(0, _pageCount - 1),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cue = _scene.sky;
    final timeText = cue.time ?? _story.skyTime;
    final skyTime = parseSkyTime(timeText, year: widget.clock().year, observer: widget.observer);
    final timeLabel = skyTime == null
        ? null
        : DateFormat.MMMd(Localizations.localeOf(context).toString())
            .add_Hm()
            .format(skyTime.add(Duration(minutes: (widget.observer.utcOffsetHours * 60).round())));
    final sky = Stack(
            fit: StackFit.expand,
            children: [
              SkyView(
                data: widget.data,
                observer: widget.observer,
                clock: widget.clock,
                autoRefresh: widget.autoRefresh,
                showBelowHorizon: true,
                time: skyTime,
                focus: SkyFocus(constellations: cue.constellations.toSet(), stars: cue.stars.toSet()),
              ),
              if (timeLabel != null)
                Positioned(
                  left: 16,
                  top: 10,
                  child: IgnorePointer(
                    child: Text(
                      l10n.storySkyTime(timeLabel),
                      style: const TextStyle(color: Colors.white60, fontSize: 12, shadows: [Shadow(color: Colors.black, blurRadius: 4)]),
                    ),
                  ),
                ),
              if (cue.caption.isNotEmpty)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 10,
                  child: IgnorePointer(
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xCC050A18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: Text(
                            cue.caption,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
    );
    final pages = PageView.builder(
            controller: _pages,
            itemCount: _pageCount,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (context, i) => i < _story.scenes.length
                ? _ScenePage(scene: _story.scenes[i], theme: theme)
                : _ParentsPage(notes: _story.parents, title: l10n.storyParents, theme: theme),
    );
    final nav = SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.storyPrev,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: _page == 0 ? null : () => _go(_page - 1),
                ),
                Expanded(
                  child: Text(
                    _isParentsPage ? l10n.storyParents : l10n.storySceneOf(_page + 1, _story.scenes.length),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.storyNext,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: _page >= _pageCount - 1 ? null : () => _go(_page + 1),
                ),
              ],
            ),
          ),
    );
    // 넓은 창(데스크톱)에서는 하늘과 글을 좌우로 나눈다. 좁은 화면(폰)은 위아래.
    return Focus(
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.arrowRight && _page < _pageCount - 1) {
          _go(_page + 1);
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft && _page > 0) {
          _go(_page - 1);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth >= 900) {
            return Row(
              children: [
                Expanded(flex: 6, child: sky),
                Expanded(
                  flex: 4,
                  child: Column(children: [Expanded(child: pages), nav]),
                ),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: sky),
              Expanded(child: pages),
              nav,
            ],
          );
        },
      ),
    );
  }
}

class _ScenePage extends StatelessWidget {
  const _ScenePage({required this.scene, required this.theme});

  final StoryScene scene;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      children: [
        Text(scene.title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        for (final p in scene.text)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(p, style: theme.textTheme.bodyLarge?.copyWith(fontSize: 18, height: 1.7)),
          ),
      ],
    );
  }
}

class _ParentsPage extends StatelessWidget {
  const _ParentsPage({required this.notes, required this.title, required this.theme});

  final List<ParentNote> notes;
  final String title;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        for (final note in notes) ...[
          Text(note.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          for (final p in note.body)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(p, style: theme.textTheme.bodyMedium?.copyWith(height: 1.6)),
            ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
