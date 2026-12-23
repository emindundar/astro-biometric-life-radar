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
    Energy.high => (4, 7),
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
      'Gücün duruyor. Uzun zamandır ertelediğin bir hevese yarım saat ver.',
      'Bugün sana yer kaldı. Aynada kendine bir göz kırp, sonra canının istediğini yap.',
    ],
    [
      'Güzel doldurdun. Şimdi yarım saat yalnızca kendin için bir şey yap.',
      'Bugün iyi yol aldın. Sevdiğin kıyafeti giy, akşamı biraz özel kıl.',
    ],
    [
      'Bugün çok şey taşıdın. Akşam sıra sende: kimseye yetişmeden otur.',
      'Koca bir günü bitirdin. Bu akşamın tek işi sensin.',
    ],
  ],
  [
    [
      'Rahat bir gündü. Sevdiğin bir eşyanı temizleyip yerine koymaya ne dersin?',
      'Vaktin var. Evdeki en güzel fincanı çıkar, içeceğini onunla iç.',
    ],
    [
      'Emeğin birikti. Kendine küçük bir güzellik seç: güzel bir müzik, güzel bir koku.',
      'Dolu geçti. Elindeki bir şeyin tadını yavaş yavaş çıkar.',
    ],
    [
      'Çok emek verdin. En yumuşak battaniye bu akşam senin.',
      'Bugün epey yük kaldırdın. Sevdiğin bir tatla günü yavaşça kapat.',
    ],
  ],
  [
    [
      'Aklın boş kalmış olabilir. Bir kitaptan on sayfa okumaya ne dersin?',
      'Hafif geçti. Sevdiğin birine uzun bir mesaj yazmanın tam sırası.',
    ],
    [
      'Kafan epey çalıştı. Akşam için kısa bir öykü ya da sevdiğin bir yayın iyi gider.',
      'Dolu bir gündü. Bugünü üç cümleyle bir deftere yaz.',
    ],
    [
      'Bugün çok şey düşündün. Telefonu bir süre başka odaya bırak.',
      'Kafan dolmuştur. Bu akşam konuşmak yok, sevdiğin bir şarkı var.',
    ],
  ],
  [
    [
      'Vaktin var. Evde bir köşeyi sevdiğin gibi yap.',
      'Rahat bir gündü. Aileden birini arayıp eski bir anıyı sormaya ne dersin?',
    ],
    [
      'Güzel çalıştın. Evin en sevdiğin köşesi seni bekliyor.',
      'Dolu geçti. Işıkları kıs, evin sesini dinle.',
    ],
    [
      'Bugün çok yoruldun. Kapıyı kapat, pijamanı giy, gerisi yarın.',
      'Koca bir gündü. Evde bu akşam hiçbir şey toplanmasa da olur.',
    ],
  ],
  [
    [
      'Oyun için enerjin var. Sevdiğin bir şeyi çiz, çal ya da söyle.',
      'Hafif bir gündü. Çocukken sevdiğin bir oyunu hatırla, bir el oyna.',
    ],
    [
      'Emek de var, keyif de olsun. Seni güldüren bir şey aç.',
      'Dolu geçti. Mutfakta bir şarkı boyunca dans etmeye ne dersin?',
    ],
    [
      'Bugün çok çalıştın. Akşam yalnızca keyif: sevdiğin filmi yeniden izle.',
      'Koca bir günün ardından alkış senin. Seni güldüren birini ara.',
    ],
  ],
  [
    [
      'Gün hafifti. Tek bir çekmeceyi düzelt, tadı şaşırtır.',
      'Vaktin var. Yarının kıyafetini şimdiden seç, sabah sana teşekkür eder.',
    ],
    [
      'İşler yoluna girdi. Listeyi kapat, bugün bu kadarı tamam.',
      'Dolu bir gündü. Masanı topla, sonra bırak dağınık kalan dağınık kalsın.',
    ],
    [
      'Bugün çok iş gördün. Kalan ne varsa cebimde durur, sen dinlen.',
      'Koca bir gündü. Düzen bu akşam izinli, sen de.',
    ],
  ],
  [
    [
      'Rahat bir gündü. Sevdiğin biriyle kısa bir yürüyüşe ne dersin?',
      'Vaktin var. Birine "günün nasıl geçti?" diye sor, sonuna kadar dinle.',
    ],
    [
      'Güzel doldurdun. Bugünü sevdiğin birine anlat.',
      'Dolu geçti. Akşam çayını biriyle paylaş.',
    ],
    [
      'Bugün çok yoruldun. Birinden küçük bir yardım istemek de olur.',
      'Koca bir gündü. Bu akşam sofrayı bir başkası kursun.',
    ],
  ],
  [
    [
      'Hafif bir gündü. Artık kullanmadığın bir şeyi ver, yerin açılsın.',
      'Vaktin var. Merak ettiğin bir konuyu sonuna kadar oku.',
    ],
    [
      'Bugün epey şey bitirdin. Aklında kalanı bir kâğıda yaz ve katla.',
      'Dolu geçti. On dakika sessizce oturmak iyi gelir.',
    ],
    [
      'Bugün çok şey taşıdın. Akşam bir şeyi bırak: yarına kalan yarına kalsın.',
      'Koca bir gündü. Kimseye açıklama yapmadan erken çekilebilirsin.',
    ],
  ],
  [
    [
      'Gücün duruyor. Hiç girmediğin bir sokağa girmeye ne dersin?',
      'Hafif bir gündü. Uzak bir şehir seç, on dakika onu oku.',
    ],
    [
      'Güzel yol aldın. Akşam başka bir ülkeden bir şarkı dinle.',
      'Dolu geçti. Pencereden en uzağa bak, gözün de gezsin.',
    ],
    [
      'Bugün çok yol gittin. Keşif bu akşam kanepeden: bir gezi filmi aç.',
      'Koca bir gündü. Bu gece yalnızca hayal kur, yol bekler.',
    ],
  ],
  [
    [
      'Gücün var. Büyük hedefin için on dakikalık minik bir adım at.',
      'Hafif bir gündü. Bu yıl başardığın üç şeyi yaz.',
    ],
    [
      'Emek verdin, görünüyor. Bugün bitirdiklerine bir daha bak.',
      'Dolu geçti. Hedefler yerinde duruyor, akşam senin.',
    ],
    [
      'Bugün çok çalıştın. Merdivende bir basamağa otur, manzaraya bak.',
      'Koca bir gündü. İşi kapat: yarının işi yarının.',
    ],
  ],
  [
    [
      'Vaktin var. Uzun zamandır yazmadığın bir arkadaşına selam ver.',
      'Hafif bir gündü. Hafta sonu için birine küçük bir plan öner.',
    ],
    [
      'Güzel doldurdun. Bugünün en komik anını bir arkadaşına anlat.',
      'Dolu geçti. Aynı şeye güldüğün insanlarla iki satır yazış.',
    ],
    [
      'Bugün çok koşturdun. Planı ertelemek ayıp değil, arkadaşın anlar.',
      'Koca bir gündü. Bu akşam kalabalık yok, bir tek iyi dost yeter.',
    ],
  ],
  [
    [
      'Hafif bir gündü. Kitabını al, bir köşeye kıvrıl.',
      'Vaktin var. Göğe beş dakika bak, hiçbir şey yapmadan.',
    ],
    [
      'Dolu geçti. Işığı kıs, sevdiğin yavaş bir müzik aç.',
      'Güzel çalıştın. Bu akşam bir saatini hiçbir şeye ayır.',
    ],
    [
      'Bugün çok yoruldun. Rahatla, bu gece erken yatmak serbest.',
      'Koca bir gündü. Bana bırak, ben nöbetteyim. Sen dinlen.',
    ],
  ],
];
