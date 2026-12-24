import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../chart/cities.dart';
import 'event_picture.dart';
import 'memory_card.dart';
import 'share_card.dart';
import 'sky_events.dart';
import 'sky_now.dart';

typedef TakePhoto = Future<Uint8List?> Function({required bool camera});

final photoProvider = Provider<TakePhoto>(
  (_) => ({required camera}) async {
    final file = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    try {
      return await file.readAsBytes();
    } finally {
      await sweepPhotos(File(file.path).parent);
      await sweepPhotos();
    }
  },
);

Future<void> sweepPhotos([Directory? folder]) async {
  final picture = RegExp(
    r'\.(jpe?g|png|hei[cf]|webp|gif|bmp)$',
    caseSensitive: false,
  );
  Future<void> sweep(Directory folder, {required bool deeper}) async {
    await for (final found in folder.list(followLinks: false)) {
      if (found is File && picture.hasMatch(found.path)) await found.delete();
      if (found is Directory && deeper) await sweep(found, deeper: false);
    }
  }

  try {
    await sweep(folder ?? await getTemporaryDirectory(), deeper: true);
  } on Object catch (_) {}
}

class MemoryScreen extends ConsumerStatefulWidget {
  const MemoryScreen({super.key, required this.events});

  final List<SkyEvent> events;

  @override
  ConsumerState<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends ConsumerState<MemoryScreen> {
  Uint8List? _photo, _card;
  bool _busy = false;
  int _caption = 0;
  String? _trouble;
  List<String> _captions = const [''];

  static const _timeless = [
    'Gökyüzünden bir an',
    'Yukarı bakınca',
    'Bunu saklamak istedim',
  ];

  SkyEvent? get _event {
    final now = ref.read(clockProvider)();
    return widget.events.where((e) => e.isOn(now)).firstOrNull;
  }

  List<String> get _tonight {
    final moon = SkyNow(ref.read(clockProvider)(), cities.first).moonLit;
    return [
      ?_event?.title,
      'Ay %${(moon * 100).round()} aydınlık',
      ..._timeless,
    ];
  }

  Future<void> _work(Future<void> Function() job, String trouble) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _trouble = null;
    });
    try {
      await job();
    } on Object {
      _trouble = trouble;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _take({required bool camera}) => _work(
    () async {
      final photo = await ref.read(photoProvider)(camera: camera);
      if (photo == null || !mounted) return;
      final captions = camera ? _tonight : _timeless;
      final card = await drawMemoryCard(photo, captions.first);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _photo = photo;
      _card = card;
      _captions = captions;
      _caption = 0;
    },
    camera
        ? 'Kamera açılamadı. Fotoğraflarından birini seçebilirsin.'
        : 'Bu fotoğraf açılamadı. Başka birini dene.',
  );

  Future<void> _reword() => _work(() async {
    final next = (_caption + 1) % _captions.length;
    final photo = _photo!;
    final card = await drawMemoryCard(photo, _captions[next]);
    if (!identical(photo, _photo)) return;
    _card = card;
    _caption = next;
  }, 'Yazı değişmedi. Yeniden dene.');

  Future<void> _share() {
    final box = context.findRenderObject()! as RenderBox;
    final from = box.localToGlobal(Offset.zero) & box.size;
    return _work(
      () => ref.read(shareProvider)(_card!, from),
      'Paylaşılamadı. Yeniden dene.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = _card;
    final trouble = _trouble;
    return StepScreen(
      step: card == null ? 'take' : 'card',
      title: 'Gökyüzü anısı',
      onBack: card == null
          ? () => Navigator.pop(context)
          : () => setState(() => _card = _photo = _trouble = null),
      actions: [
        if (card == null) ...[
          PushButton.text(
            'Fotoğraf çek',
            onPressed: _busy ? null : () => _take(camera: true),
          ),
          PushButton.text(
            'Fotoğraflarından seç',
            second: true,
            onPressed: _busy ? null : () => _take(camera: false),
          ),
        ] else ...[
          PushButton.text('Paylaş', onPressed: _busy ? null : _share),
          TextButton(
            onPressed: _busy ? null : _reword,
            child: const Text('Yazıyı değiştir'),
          ),
        ],
      ],
      body: Column(
        spacing: 16,
        children: [
          if (card == null) ...[
            _EmptyFrame(_event),
            PiloSays(
              trouble ?? _event?.title ?? 'Gökyüzünü yakala',
              detail: trouble == null
                  ? 'Ay, bulutlar ya da gün batımı. Fotoğrafını çek, ben de yanına oturayım.'
                  : null,
              pose: 'gaze',
            ),
          ] else ...[
            _Developing(card, caption: _captions[_caption]),
            if (trouble != null)
              Semantics(liveRegion: true, child: Text(trouble)),
          ],
        ],
      ),
    );
  }
}

class _EmptyFrame extends StatelessWidget {
  const _EmptyFrame(this.event);

  final SkyEvent? event;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: -0.05,
      child: Container(
        width: 200,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 44),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8EC),
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: AspectRatio(
          aspectRatio: 0.9,
          child: ColoredBox(
            color: night,
            child: Center(
              child: switch (event) {
                final event? => EventPicture(event, size: 130),
                null => const Art('moon', size: 110),
              },
            ),
          ),
        ),
      ),
    ),
  );
}

class _Developing extends StatelessWidget {
  const _Developing(this.card, {required this.caption});

  final Uint8List card;
  final String caption;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 1800,
    ),
    curve: Curves.easeInOut,
    builder: (_, time, child) => Transform.rotate(
      angle: (1 - time) * 0.12,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            child!,
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(color: night.withValues(alpha: 1 - time)),
              ),
            ),
          ],
        ),
      ),
    ),
    child: Image.memory(
      card,
      height: MediaQuery.sizeOf(context).height * 0.56,
      gaplessPlayback: true,
      semanticLabel: 'Hatıra kartın: $caption',
    ),
  );
}
