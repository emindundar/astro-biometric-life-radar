import '../stars/birth_chart.dart';
import '../time/touch.dart';
import 'two.dart';

typedef Bond = ({Planet mine, Planet theirs, int angle, double miss});

const _near = [
  Planet.sun,
  Planet.moon,
  Planet.mercury,
  Planet.venus,
  Planet.mars,
];

double bondReach(int angle) => angle == 60 ? 3 : 5;

List<Bond> bondsOf(Two two) {
  final mine = BirthChart(two.chartBirth);
  final theirs = BirthChart(two.person.birth);
  return [
    for (final a in _near)
      for (final b in _near)
        for (final angle in angles)
          if (mine.missesWith(theirs, a, b, angle) case final misses
              when misses.every((miss) => miss <= bondReach(angle)))
            (
              mine: a,
              theirs: b,
              angle: angle,
              miss: misses.reduce((x, y) => x > y ? x : y),
            ),
  ]..sort((x, y) => x.miss.compareTo(y.miss));
}

String bondKey(Bond bond) {
  final (a, b) = bond.mine.index <= bond.theirs.index
      ? (bond.mine, bond.theirs)
      : (bond.theirs, bond.mine);
  return '${a.name}/${b.name}';
}

List<Bond> toldBonds(List<Bond> bonds) {
  final keys = <String>{};
  return [
    for (final bond in bonds)
      if (keys.add(bondKey(bond))) bond,
  ].take(3).toList();
}

String bondText(Bond bond) =>
    bondTexts[bondKey(bond)]![bond.angle == 90 || bond.angle == 180 ? 1 : 0];

const bondTexts = {
  'sun/sun': [
    'Aynı şeye sevinmek kolay. Biriniz parlarken öteki de ısınır.',
    'İki ayrı tarz, tek masa. Sırayla başrol olunca ikiniz de keyif alırsınız.',
  ],
  'sun/moon': [
    'Birinizin isteği, ötekinin duygusuyla aynı yöne bakar. Eski dost hissi buradan gelir.',
    'Biriniz "yapalım" derken öteki "nasıl hissediyorum?" diye sorar. İkisi birlikte sorulunca tamam.',
  ],
  'sun/mercury': [
    'Birinizin sözü, ötekini kendisi gibi hissettirir. Sohbetiniz kolay açılır.',
    'Aynı cümleyi iki ayrı yerden duyarsınız. "Ne demek istedin?" iyi bir köprü.',
  ],
  'sun/venus': [
    'Beğenmek ve beğenilmek kolay. Küçük bir iltifat burada uzun yaşar.',
    'Zevkler ayrı düşebilir. Ortadaki tatlıyı bulmak oyunun parçası.',
  ],
  'sun/mars': [
    'Biriniz isteyince öteki kolları sıvar. Birlikte iş bitirmek keyifli.',
    'Tatlı bir rekabet var. Aynı takımda oynayınca hız ikiye katlanır.',
  ],
  'moon/moon': [
    'Neyin iyi geldiğini anlatmadan anlarsınız. Birlikte susmak da rahat.',
    'Biriniz kalabalıkta, öteki sessizlikte dinlenebilir. Sormak yeter.',
  ],
  'moon/mercury': [
    'Biri hisseder, öteki kelimesini bulur. İçini dökmek burada kolay.',
    'Biri çözüm arar, öteki dinlenmek ister. "Dinleyeyim mi, düşüneyim mi?" güzel bir soru.',
  ],
  'moon/venus': [
    'Şefkat iki yöne de akar. Küçük ilgiler büyük yer tutar.',
    'Sevgiyi iki ayrı dilde söylersiniz. Ötekinin dilinden bir kelime öğrenmek tatlı.',
  ],
  'moon/mars': [
    'Biri hissettirir, öteki harekete geçer. Yanında cesaret bulmak kolay.',
    'Birinin hızı ötekine fazla gelebilir. Bir nefeslik ara ikinize de yakışır.',
  ],
  'mercury/mercury': [
    'Laf lafı açar. Yarım cümleyi öteki tamamlayabilir.',
    'İki ayrı düşünme yolu. Tartışma değil, beyin fırtınası sayın.',
  ],
  'mercury/venus': [
    'Güzel söz burada kolay. Birbirinize şarkı ve söz göndermek size yakışır.',
    'Şaka ile iltifat karışabilir. Gülümseyerek söyleyince yerini bulur.',
  ],
  'mercury/mars': [
    'Fikir çabucak plana döner. Biri söyler, öteki başlatır.',
    'Sohbet hızlanınca sesler de hızlanır. Sırayla konuşmak işi çözer.',
  ],
  'venus/venus': [
    'Aynı şeyleri güzel bulursunuz. Birlikte seçilen her şey kolay.',
    'Zevkleriniz iki ayrı vitrin. Birbirinize sevdiğiniz bir şeyi gösterin.',
  ],
  'venus/mars': [
    'Biri ister, öteki davet eder. Birlikteyken ortam canlanır.',
    'Biri hızlı, öteki nazlı. Adımı uydurmak dans gibi.',
  ],
  'mars/mars': [
    'Aynı tempoda yürürsünüz. Birlikte spor, gezi ya da taşınma size göre.',
    'İki motor, iki yön. Görevi bölüşünce ikisi de hız kesmez.',
  ],
};
