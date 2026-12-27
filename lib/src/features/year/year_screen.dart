import 'dart:isolate';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/explain.dart';
import '../../ui/sections.dart';
import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import '../moon/moon_days.dart';
import '../moon/moon_texts.dart' show eclipseNames;
import '../sky/share_card.dart';
import '../sky/sky_events.dart' show clockOf;
import '../stars/birth_chart_texts.dart';
import '../stars/know_screen.dart';
import '../stars/natal.dart';
import '../stars/reading_texts.dart' show signPlaces;
import '../stars/terms.dart';
import '../time/time_screens.dart' show ageOn;
import '../time/time_wheel.dart' show planetArt;
import '../time/touch_texts.dart';
import 'sky_year.dart';
import 'year_card.dart';
import 'year_texts.dart';

final yearMakerProvider =
    Provider<Future<SkyYear> Function(BirthData birth, int year)>(
      (_) =>
          (birth, year) => Isolate.run(() => SkyYear(birth, year).ready()),
    );

final skyYearProvider = FutureProvider.autoDispose.family<SkyYear?, int>(
  (ref, year) async => switch (ref.watch(natalProvider)) {
    final natal? => ref.watch(yearMakerProvider)(natal.birth, year),
    null => null,
  },
  retry: (_, _) => null,
);

void openYear(BuildContext context, int year) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => YearScreen(year)),
);

class YearNote extends StatelessWidget {
  const YearNote(this.now, {super.key});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final year = yearShownOn(now);
    return SideNote(
      'almanac',
      '$year gökyüzün',
      'Bu yıl haritanda hangi konular öne çıkıyor, tutulmalar nereye '
          'düşüyor? Bir dakikada gez.',
      action: TextButton(
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: () => openYear(context, year),
        child: Text('$year yılımı aç'),
      ),
    );
  }
}

typedef _Page = ({String art, String title, List<String> words, Meaning? ask});

class YearScreen extends ConsumerStatefulWidget {
  const YearScreen(this.year, {super.key});

  final int year;

  @override
  ConsumerState<YearScreen> createState() => _YearScreenState();
}

class _YearScreenState extends ConsumerState<YearScreen> {
  int _open = 0;

  @override
  Widget build(BuildContext context) {
    final sky = ref.watch(skyYearProvider(widget.year));
    final year = sky.isLoading || sky.hasError ? null : sky.value;
    if (year == null) {
      final isWaiting = sky.isLoading;
      return StepScreen(
        step: 'wait',
        title: '${widget.year} gökyüzün',
        onBack: () => Navigator.pop(context),
        body: PiloSays(
          isWaiting ? 'Yılına bakıyorum...' : 'Yılını hesaplayamadım',
          pose: 'gaze',
          detail: isWaiting
              ? 'Bütün gezegenleri tek tek yerine koyuyorum.'
              : 'Geri dönüp yeniden açar mısın?',
        ),
      );
    }
    final pages = _pagesOf(context, year);
    final open = min(_open, pages.length);
    final isLast = open == pages.length;
    return StepScreen(
      step: open,
      title: '${widget.year} gökyüzün',
      progress: (open + 1) / (pages.length + 1),
      onBack: () =>
          open == 0 ? Navigator.pop(context) : setState(() => _open = open - 1),
      body: isLast ? _Months(year) : _page(context, pages[open]),
      actions: [
        if (isLast) ...[
          ShareButton('Yılımı paylaş', draw: () => drawYearCard(year)),
          PushButton.text(
            'Bitir',
            second: true,
            onPressed: () => Navigator.pop(context),
          ),
        ] else
          PushButton.text(
            open == pages.length - 1 ? 'Ay ay göster' : 'Devam',
            onPressed: () => setState(() => _open = open + 1),
          ),
      ],
    );
  }

  Widget _page(BuildContext context, _Page page) {
    final text = Theme.of(context).textTheme;
    return Column(
      spacing: 14,
      children: [
        Pop(child: Art(page.art, size: 210)),
        if (page.ask case final meaning?)
          Ask(page.title, meaning, isCentered: true, style: text.headlineMedium)
        else
          Semantics(
            header: true,
            child: Text(
              page.title,
              textAlign: TextAlign.center,
              style: text.headlineMedium,
              textScaler: headingScaler(context),
            ),
          ),
        for (final (i, words) in page.words.indexed)
          Text(
            words,
            textAlign: TextAlign.center,
            style: i == 0 ? text.titleMedium : null,
          ),
      ],
    );
  }

  List<_Page> _pagesOf(BuildContext context, SkyYear year) {
    final words = MaterialLocalizations.of(context);
    String day(DateTime at) => words.formatShortMonthDay(at);
    String moves(String name, List<Stay> stays) => [
      for (final stay in stays.skip(1))
        '${day(stay.from)}: $name ${stay.house}. eve geçiyor, konusu '
            '${houseTopics[stay.house - 1]}.',
    ].join(' ');
    final grow = SkyYear.mainHouse(year.jupiter);
    final effort = SkyYear.mainHouse(year.saturn);
    final rare = year.rare;
    return [
      (
        art: 'jupiter',
        title: 'Büyüdüğün yer',
        ask: houseTold(
          year.birth,
          title: 'Büyüdüğün yer',
          yours:
              'Jüpiter astrolojide büyümeyi ve genişlemeyi anlatır. Bu yıl haritanda en uzun durduğu ev, bunun hangi konuda öne çıktığını gösterir.',
        ),
        words: [
          growTexts[grow - 1],
          'Jüpiter bu yıl en uzun ${year.natal.houseName(grow)} duruyor: '
              '${houseTopics[grow - 1]}. '
              'Astrolojide genişlemeyi anlatır.',
          if (year.jupiter.length > 1) moves('Jüpiter', year.jupiter),
        ],
      ),
      (
        art: 'saturn',
        title: 'Emek verdiğin yer',
        ask: houseTold(
          year.birth,
          title: 'Emek verdiğin yer',
          yours:
              'Satürn astrolojide emeği ve sınırı anlatır. Bu yıl haritanda en uzun durduğu ev, bunun hangi konuda öne çıktığını gösterir.',
        ),
        words: [
          effortTexts[effort - 1],
          'Satürn bu yıl en uzun ${year.natal.houseName(effort)} duruyor: '
              '${houseTopics[effort - 1]}. '
              'Astrolojide emeği ve sınırı anlatır.',
          if (year.saturn.length > 1) moves('Satürn', year.saturn),
        ],
      ),
      if (rare != null)
        (
          art: planetArt[rare.found.touch.mover]!,
          title: switch (rare.before == null
              ? null
              : ageOn(rare.before!, rare.found.days.first)) {
            null => 'Hayatında ilk kez tam',
            final years when years >= 3 => '$years yıl sonra yeniden',
            _ => 'Yılın yavaş dokunuşu',
          },
          ask: Term.touch.meaning,
          words: [
            '${touchTitle(rare.found.touch)}: ${rare.found.days.map(day).join(', ')}.',
            touchText(rare.found.touch),
            if (rare.before case final before?)
              'En son ${words.formatFullDate(before)} günü tam olmuştu. O gün '
                  '${ageOn(year.birth.date, before)} yaşındaydın.',
          ],
        ),
      if (year.sunBack case final at?)
        (
          art: 'party',
          title: 'Gerçek doğum günün',
          ask: null,
          words: [
            '${day(at)}, saat ${clockOf(at)} sularında',
            'Güneş o sırada, gökyüzünde doğduğun andaki yerine dönüyor. '
                'Astrolojide yeni yaşın o an başlar.',
            'Takvimdeki gününle bir gün oynayabilir: Güneş\'in turu 365 gün '
                've yaklaşık altı saat sürer.',
          ],
        ),
      if (year.eclipses.isNotEmpty)
        (
          art: 'moon',
          title: '${year.eclipses.length} tutulma',
          ask: Term.eclipse.meaning,
          words: [
            'Astrolojide tutulma, bir konunun altını çizen gün sayılır.',
            'Şehrinden görünenleri yaklaşınca Gökyüzü takvimi haber verir. '
                'Yarı gölge olanlar gözle zor seçilir, orada yazmaz.',
            for (final turn in year.eclipses)
              '${day(turn.at)}: ${signPlaces[turn.sign]} '
                  '${eclipseNames[turn.eclipse]}, '
                  '${year.natal.houseName(year.houseOfTurn(turn))}. '
                  'Konusu ${houseTopics[year.houseOfTurn(turn) - 1]}.',
          ],
        ),
      if (year.retros.isNotEmpty)
        (
          art: 'mercury',
          title: 'Geri bakma günleri',
          ask: Term.retro.meaning,
          words: [
            'Geri görünen gezegen astrolojide yeniden okumayı, eski bir konuya '
                'dönmeyi anlatır.',
            for (final retro in year.retros)
              '${planetNames[retro.planet]}: ${day(retro.from)} - '
                  '${day(retro.to)}, ${year.natal.houseName(retro.house)}'
                  '${retro.isOneHouse ? '' : ' başlıyor'}.',
          ],
        ),
    ];
  }
}

typedef _Entry = ({DateTime day, String art, String title, Meaning meaning});

class _Months extends StatelessWidget {
  const _Months(this.year);

  final SkyYear year;

  List<_Entry> get _entries => [
    for (final (:touch, :days) in year.touches)
      if (!touch.point.isSlow || touch.isReturn || isMilestone(touch))
        for (final day in days)
          (
            day: day,
            art: planetArt[touch.mover]!,
            title: touchTitle(touch),
            meaning: Term.touch.told(
              title: touchTitle(touch),
              yours: touchText(touch),
            ),
          ),
    for (final turn in year.eclipses)
      (
        day: DateUtils.dateOnly(turn.at),
        art: turn.phase == Phase.fresh ? 'sun' : 'moon',
        title: switch (turn.eclipse) {
          Eclipse.faint => 'Yarı gölge Ay tutulması',
          final eclipse => eclipseNames[eclipse]!,
        },
        meaning: Term.eclipse.meaning,
      ),
    for (final retro in year.retros) ...[
      if (retro.from.year == year.year)
        (
          day: retro.from,
          art: planetArt[retro.planet]!,
          title: '${planetNames[retro.planet]} retrosu başlıyor',
          meaning: Term.retro.meaning,
        ),
      if (retro.to.year == year.year)
        (
          day: retro.to,
          art: planetArt[retro.planet]!,
          title: '${planetNames[retro.planet]} retrosu bitiyor',
          meaning: Term.retro.meaning,
        ),
    ],
  ]..sort((a, b) => a.day.compareTo(b.day));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final words = MaterialLocalizations.of(context);
    final entries = _entries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        const PiloSays(
          'Yılın ay ay',
          pose: 'give',
          detail:
              'Gezegenlerin haritana dokunduğu günler. O günlerde ne '
              'yaşayacağını sen yazacaksın.',
        ),
        if (!year.isTimed)
          const Text(
            'Doğum saatin olmadığı için yavaş gezegenlerin haritana dokunduğu '
            'günler burada yok.',
            textAlign: TextAlign.center,
          ),
        for (var month = 1; month <= 12; month++)
          if ([
                for (final entry in entries)
                  if (entry.day.month == month) entry,
              ]
              case final mine when mine.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                header: true,
                child: Text(
                  words.formatMonthYear(DateTime(year.year, month)),
                  style: text.titleLarge,
                  textScaler: headingScaler(context),
                ),
              ),
            ),
            for (final entry in mine)
              Row(
                spacing: 12,
                children: [
                  Art('tab_${entry.art}', size: 36),
                  Expanded(
                    child: Ask(
                      '${words.formatShortMonthDay(entry.day)}: ${entry.title}',
                      entry.meaning,
                      isHeader: false,
                    ),
                  ),
                ],
              ),
          ],
        const KnowButton(),
        Text(
          'Resimde yalnızca iki konun yazar. Burcun, doğum günün ve tarihler '
          'yazmaz ama astroloji bilen biri konulardan burcunu tahmin edebilir.',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
      ],
    );
  }
}
