import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

typedef _Spot = ({Offset at, double wide, bool isHidden});

class _Book {
  _Book(this.told, this.program, this.beads);

  final Map<String, dynamic> told;
  final ui.FragmentProgram program;
  final List<ui.Image> beads;

  static Future<_Book>? _open;

  static Future<_Book> open() =>
      _open ??= _read()
        ..onError<Object>((error, stack) {
          _open = null;
          Error.throwWithStackTrace(error, stack);
        }).ignore();

  static Future<_Book> _read() async => _Book(
    jsonDecode(await rootBundle.loadString('assets/art/films.json'))
        as Map<String, dynamic>,
    await ui.FragmentProgram.fromAsset('shaders/film.frag'),
    [
      for (final name in const ['bead', 'pearl'])
        await _next(await _codec('assets/art/$name.webp')),
    ],
  );
}

Future<void> warmFilms() => _Book.open();

Future<ui.Codec> _codec(String asset) async => ui
    .instantiateImageCodecFromBuffer(await ui.ImmutableBuffer.fromAsset(asset));

Future<ui.Image> _next(ui.Codec codec) async =>
    (await codec.getNextFrame()).image;

class _Key {
  const _Key(this.picture, this.move);

  final ui.Image picture, move;

  void dispose() {
    picture.dispose();
    move.dispose();
  }
}

class FilmReel {
  FilmReel._(this._book, this.name, this._pictures, this._moves)
    : _told = _book.told[name] as Map<String, dynamic>,
      _shader = _book.program.fragmentShader();

  static Future<FilmReel> open(String name) async {
    final book = await _Book.open();
    final reel = FilmReel._(
      book,
      name,
      await _codec('assets/art/$name.webp'),
      await _codec('assets/art/$name.move.webp'),
    );
    reel
      .._here = await reel._read()
      .._then = await reel._read();
    return reel;
  }

  final _Book _book;
  final String name;
  final Map<String, dynamic> _told;
  final ui.Codec _pictures, _moves;
  final ui.FragmentShader _shader;

  late _Key _here, _then;
  _Key? _after;
  bool _isReading = false, _isDone = false;
  int _key = 0;
  double _part = 0;

  int get _keys => _told['keys'] as int;

  Future<_Key> _read() async =>
      _Key(await _next(_pictures), await _next(_moves));

  Future<void> _readAhead() async {
    if (_isReading || _after != null || _isDone) return;
    _isReading = true;
    final key = await _read();
    _isReading = false;
    if (_isDone) {
      key.dispose();
      _close();
    } else {
      _after = key;
    }
  }

  void advance(Duration time) {
    _part += time.inMicroseconds / 1000 / (_told['millis'] as int);
    if (_part >= 1) {
      if (_after case final after?) {
        _here.dispose();
        _here = _then;
        _then = after;
        _after = null;
        _key = (_key + 1) % _keys;
        _part = (_part - 1).clamp(0, 1);
      } else {
        _part = 1;
      }
    }
    _readAhead();
  }

  List<_Spot> _spots() {
    final paths = _told['beads'] as List?;
    if (paths == null) return const [];
    return [
      for (final path in paths.cast<List>())
        () {
          final time = (_key + _part) * path.length / _keys;
          final from = (path[time.floor() % path.length] as List).cast<num>();
          final to = (path[(time.floor() + 1) % path.length] as List)
              .cast<num>();
          final part = time - time.floor();
          return (
            at: Offset.lerp(
              Offset(from[0].toDouble(), from[1].toDouble()),
              Offset(to[0].toDouble(), to[1].toDouble()),
              part,
            )!,
            wide: from[2].toDouble(),
            isHidden: (part < 0.5 ? from : to)[3] == 1,
          );
        }(),
    ];
  }

  void paint(Canvas canvas, Rect place, {Color? tint}) {
    final side = place.width;
    final spots = _spots();
    final filter = tint == null
        ? null
        : ColorFilter.mode(tint, BlendMode.modulate);
    void beads({required bool isHidden}) {
      for (final (index, spot) in spots.indexed) {
        if (spot.isHidden != isHidden) continue;
        final picture = _book.beads[index == 0 ? 0 : 1];
        canvas.drawImageRect(
          picture,
          Offset.zero &
              Size(picture.width.toDouble(), picture.height.toDouble()),
          Rect.fromCenter(
            center: spot.at * side,
            width: spot.wide * side * 1.02,
            height: spot.wide * side * 1.02,
          ),
          Paint()
            ..filterQuality = FilterQuality.medium
            ..colorFilter = filter,
        );
      }
    }

    _shader
      ..setFloat(0, side)
      ..setFloat(1, side)
      ..setFloat(2, _part)
      ..setFloat(3, (_told['reach'] as num).toDouble())
      ..setImageSampler(0, _here.picture, filterQuality: FilterQuality.medium)
      ..setImageSampler(1, _then.picture, filterQuality: FilterQuality.medium)
      ..setImageSampler(2, _here.move, filterQuality: FilterQuality.low);
    canvas
      ..save()
      ..translate(place.left, place.top);
    beads(isHidden: true);
    canvas.drawRect(
      Offset.zero & Size.square(side),
      Paint()
        ..shader = _shader
        ..colorFilter = filter,
    );
    beads(isHidden: false);
    canvas.restore();
  }

  void dispose() {
    _isDone = true;
    _here.dispose();
    _then.dispose();
    _after?.dispose();
    _shader.dispose();
    if (!_isReading) _close();
  }

  void _close() {
    _pictures.dispose();
    _moves.dispose();
  }
}

class Film extends StatefulWidget {
  const Film(this.name, {super.key, required this.size, this.tint});

  final String name;
  final double size;
  final Color? tint;

  @override
  State<Film> createState() => _FilmState();
}

class _FilmState extends State<Film> with SingleTickerProviderStateMixin {
  static const _fade = Duration(milliseconds: 160);

  late final Ticker _ticker = createTicker(_tick);
  final _beat = ValueNotifier(0);
  FilmReel? _reel, _old;
  bool _isBroken = false;
  Duration _last = Duration.zero, _shown = _fade;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(Film old) {
    super.didUpdateWidget(old);
    if (old.name != widget.name) _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  Future<void> _load() async {
    final name = widget.name;
    final FilmReel reel;
    try {
      reel = await FilmReel.open(name);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'film'),
      );
      if (mounted) setState(() => _isBroken = true);
      return;
    }
    if (!mounted || widget.name != name) return reel.dispose();
    setState(() {
      _old?.dispose();
      _old = _reel;
      _reel = reel;
      _isBroken = false;
      _shown = _old == null ? _fade : Duration.zero;
    });
    _run();
  }

  void _run() {
    final moves = _reel != null && !MediaQuery.disableAnimationsOf(context);
    if (moves && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!moves) {
      _ticker.stop();
      _dropOld();
    }
  }

  void _dropOld() {
    _old?.dispose();
    _old = null;
    _shown = _fade;
  }

  bool get _isOnScreen {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return false;
    final corner = box.localToGlobal(Offset.zero);
    return (corner & box.size).overlaps(
      Offset.zero & MediaQuery.sizeOf(context),
    );
  }

  void _tick(Duration now) {
    final step = now - _last;
    _last = now;
    if (!_isOnScreen) return;
    if (_old != null) {
      _shown += step;
      if (_shown >= _fade) _dropOld();
    }
    _reel!.advance(step);
    _beat.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _beat.dispose();
    _reel?.dispose();
    _old?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: _isBroken
        ? Image.asset(
            'assets/art/${widget.name}.webp',
            width: widget.size,
            height: widget.size,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            color: widget.tint,
            colorBlendMode: BlendMode.modulate,
          )
        : CustomPaint(size: Size.square(widget.size), painter: _Painter(this)),
  );
}

class _Painter extends CustomPainter {
  _Painter(this.film)
    : reel = film._reel,
      tint = film.widget.tint,
      super(repaint: film._beat);

  final _FilmState film;
  final FilmReel? reel;
  final Color? tint;

  @override
  void paint(Canvas canvas, Size size) {
    final place = Offset.zero & size;
    final old = film._old;
    if (old == null) return film._reel?.paint(canvas, place, tint: tint);
    final share = film._shown.inMicroseconds / _FilmState._fade.inMicroseconds;
    old.paint(canvas, place, tint: tint);
    canvas.saveLayer(
      place,
      Paint()..color = Colors.white.withValues(alpha: share.clamp(0, 1)),
    );
    film._reel!.paint(canvas, place, tint: tint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Painter old) => old.reel != reel || old.tint != tint;
}
