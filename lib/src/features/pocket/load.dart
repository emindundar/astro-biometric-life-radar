import '../daily/daily_card.dart';
import 'pocket.dart';

/// How full the user's day was, from the jobs they finished themselves.
enum Load {
  light('Hafif bir gün'),
  full('Dolu bir gün'),
  heavy('Koca bir gün');

  const Load(this.title);

  final String title;
}

/// A light job is 1 point, a medium one 2, a heavy one 3.
int pointsOf(Iterable<Job> jobs) =>
    jobs.fold(0, (sum, job) => sum + job.needs.index + 1);

/// The same work weighs more on a day that began tired: the body decides.
Load loadOf(int points, Energy energy) {
  final (full, heavy) = switch (energy) {
    Energy.low => (2, 4),
    Energy.mid => (3, 6),
    Energy.high => (3, 7),
  };
  return points >= heavy
      ? Load.heavy
      : points >= full
      ? Load.full
      : Load.light;
}

/// What Pilo proposes after such a day, coloured by the [house] the moon is in.
String restFor(int house, Load load, DateTime day) {
  final pair = restTexts[house - 1][load.index];
  return pair[DateTime.utc(
        day.year,
        day.month,
        day.day,
      ).difference(DateTime.utc(2026)).inDays %
      pair.length];
}

/// [house - 1][load][variant]. The rules of docs/content-rules.md apply.
const restTexts = [
  [
    [
      'Bugün yükün hafif. Ertelediğin bir hevese yarım saat ver.',
      'Bugün sana yer kaldı. Aynada kendine bir göz kırp, sonra canının istediğini yap.',
    ],
    [
      'Günü güzel doldurdun. Şimdi yarım saat yalnızca kendin için bir şey yap.',
      'Bugün iyi yol aldın. Sevdiğin kıyafeti giy, akşamı biraz özel kıl.',
    ],
    [
      'Bugün çok şey taşıdın. Akşam sıra sende: kimseye yetişmeden otur.',
      'Koca bir gün bu. Akşamın tek işi sensin.',
    ],
  ],
  [
    [
      'Bugün yükün hafif. Sevdiğin bir eşyanı temizleyip yerine koymaya ne dersin?',
      'Vaktin olursa: evdeki en güzel fincanı çıkar, içeceğini onunla iç.',
    ],
    [
      'Emeğin birikti. Kendine küçük bir güzellik seç: güzel bir müzik, güzel bir koku.',
      'Bugün dolu. Elindeki bir şeyin tadını yavaş yavaş çıkar.',
    ],
    [
      'Çok emek verdin. En yumuşak battaniye bu akşam senin.',
      'Bugün epey yük kaldırdın. Sevdiğin bir tatla günü yavaşça kapat.',
    ],
  ],
  [
    [
      'Bugün yükün hafif. Bir kitaptan on sayfa okumaya ne dersin?',
      'Bugün yükün hafif. Sevdiğin birine uzun bir mesaj yazmanın tam sırası.',
    ],
    [
      'Bugün dolu. Akşam için kısa bir öykü ya da sevdiğin bir yayın iyi gider.',
      'Bugün dolu. Bugünü üç cümleyle bir deftere yaz.',
    ],
    [
      'Bugün epey iş gördün. Telefonu bir süre başka odaya bırak.',
      'Koca bir gün bu. Akşam sessizlik ve sevdiğin bir şarkı yeter.',
    ],
  ],
  [
    [
      'Vaktin olursa: evde bir köşeyi sevdiğin gibi yap.',
      'Bugün yükün hafif. Aileden birini arayıp eski bir anıyı sormaya ne dersin?',
    ],
    [
      'Güzel çalıştın. Evin en sevdiğin köşesi seni bekliyor.',
      'Bugün dolu. Işıkları kıs, evin sesini dinle.',
    ],
    [
      'Bugün çok yoruldun. Kapıyı kapat, pijamanı giy, gerisi yarın.',
      'Koca bir gün bu. Evde bu akşam hiçbir şey toplanmasa da olur.',
    ],
  ],
  [
    [
      'Biraz oyuna ne dersin? Sevdiğin bir şeyi çiz, çal ya da söyle.',
      'Bugün yükün hafif. Çocukken sevdiğin bir oyunu hatırla, bir el oyna.',
    ],
    [
      'Emek de var, keyif de olsun. Seni güldüren bir şey aç.',
      'Bugün dolu. Mutfakta bir şarkı boyunca dans etmeye ne dersin?',
    ],
    [
      'Bugün çok çalıştın. Akşam yalnızca keyif: sevdiğin filmi yeniden izle.',
      'Koca bir gün bu, alkış senin. Seni güldüren birini ara.',
    ],
  ],
  [
    [
      'Bugün yükün hafif. Tek bir çekmeceyi düzelt, tadı şaşırtır.',
      'Vaktin olursa: yarının kıyafetini şimdiden seç, sabahın kolaylaşsın.',
    ],
    [
      'Bugün epey iş gördün. İstersen bugünlük bu kadar yeter.',
      'Bugün dolu. Masanı topla, sonra bırak dağınık kalan dağınık kalsın.',
    ],
    [
      'Bugün çok iş gördün. Kalan ne varsa cebimde durur, sen dinlen.',
      'Koca bir gün bu. Düzen bu akşam izinli, sen de.',
    ],
  ],
  [
    [
      'Bugün yükün hafif. Sevdiğin biriyle kısa bir yürüyüşe ne dersin?',
      'Vaktin olursa: birine "günün nasıl geçti?" diye sor, sonuna kadar dinle.',
    ],
    [
      'Günü güzel doldurdun. Bugünü sevdiğin birine anlat.',
      'Bugün dolu. Akşam çayını biriyle paylaş.',
    ],
    [
      'Bugün çok yoruldun. Birinden küçük bir yardım istemek de olur.',
      'Koca bir gün bu. Bu akşam sofrayı bir başkası kursun.',
    ],
  ],
  [
    [
      'Bugün yükün hafif. Artık kullanmadığın bir şeyi ver, yerin açılsın.',
      'Vaktin olursa: merak ettiğin bir konuyu sonuna kadar oku.',
    ],
    [
      'Bugün emek verdin. Aklında kalanı bir kâğıda yaz ve katla.',
      'Bugün dolu. On dakika sessizce oturmaya ne dersin?',
    ],
    [
      'Bugün çok şey taşıdın. Akşam bir şeyi bırak: yarına kalan yarına kalsın.',
      'Koca bir gün bu. Kimseye açıklama yapmadan erken çekilebilirsin.',
    ],
  ],
  [
    [
      'Haritada hiç gitmediğin bir sokak seç, bir gündüz uğrarsın.',
      'Bugün yükün hafif. Uzak bir şehir seç, on dakika onu oku.',
    ],
    [
      'Güzel yol aldın. Akşam başka bir ülkeden bir şarkı dinle.',
      'Bugün dolu. Pencereden en uzağa bak, gözün de gezsin.',
    ],
    [
      'Bugün çok iş gördün. Keşif bu akşam kanepeden: bir gezi filmi aç.',
      'Koca bir gün bu. Bu gece yalnızca hayal kur, yol bekler.',
    ],
  ],
  [
    [
      'Büyük hedefin için on dakikalık minik bir adım atmaya ne dersin?',
      'Bugün yükün hafif. Bu yıl başardığın üç şeyi yaz.',
    ],
    [
      'Emek verdin, görünüyor. Bugün yaptığına bir daha bak.',
      'Bugün dolu. Hedefler yerinde duruyor, akşam senin.',
    ],
    [
      'Bugün çok çalıştın. Tırmanış dursun, biraz manzaraya bak.',
      'Koca bir gün bu. İşi kapat: yarının işi yarının.',
    ],
  ],
  [
    [
      'Vaktin olursa: uzun zamandır yazmadığın bir arkadaşına selam ver.',
      'Bugün yükün hafif. Hafta sonu için birine küçük bir plan öner.',
    ],
    [
      'Günü güzel doldurdun. Bugünün en komik anını bir arkadaşına anlat.',
      'Bugün dolu. Aynı şeye güldüğün insanlarla iki satır yazış.',
    ],
    [
      'Bugün çok iş gördün. Bu akşam bir arkadaşına kısa bir selam yeter.',
      'Koca bir gün bu. Bu akşam kalabalık yok, bir tek iyi dost yeter.',
    ],
  ],
  [
    [
      'Bugün yükün hafif. Kitabını al, bir köşeye kıvrıl.',
      'Vaktin olursa: göğe beş dakika bak, hiçbir şey yapmadan.',
    ],
    [
      'Bugün dolu. Işığı kıs, sevdiğin yavaş bir müzik aç.',
      'Güzel çalıştın. Bu akşam bir saatini hiçbir şeye ayır.',
    ],
    [
      'Bugün çok yoruldun. Rahatla, bu gece erken yatmak serbest.',
      'Koca bir gün bu. Bana bırak, ben nöbetteyim. Sen dinlen.',
    ],
  ],
];
