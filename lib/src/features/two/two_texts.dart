/// The rules of docs/content-rules.md apply: two people are alike or
/// different, never right or wrong for each other. The words must fit a
/// mother, a friend and a partner alike.
library;

/// By the elements of the two suns, in the order fire, earth, air, water:
/// fire-fire, fire-earth, fire-air, fire-water, earth-earth, ...
const pairTitles = [
  (
    name: 'Şenlik ateşi',
    line: 'İki ateş yan yana: biri söyler söylemez öteki yola çıkar.',
  ),
  (
    name: 'Sıcak ekmek',
    line: 'Ateşle toprak: biri hevesi getirir, öteki sofrayı kurar.',
  ),
  (name: 'Havai fişek', line: 'Ateşle hava: biri fikri atar, öteki parlatır.'),
  (name: 'Demli çay', line: 'Ateşle su: biri kaynatır, öteki yumuşatır.'),
  (name: 'Dağ evi', line: 'İki toprak yan yana: acelesi yok, yeri belli.'),
  (name: 'Uçurtma', line: 'Toprakla hava: biri ipi tutar, öteki göğe çıkar.'),
  (name: 'Gizli bahçe', line: 'Toprakla su: biri yer açar, öteki yeşertir.'),
  (
    name: 'Rüzgâr gülü',
    line: 'İki hava yan yana: laf lafı açar, saat unutulur.',
  ),
  (
    name: 'Yaz yağmuru',
    line: 'Havayla su: biri anlatır, öteki kalbiyle dinler.',
  ),
  (
    name: 'Gece denizi',
    line: 'İki su yan yana: çoğu şey söylenmeden anlaşılır.',
  ),
];

/// By how the two suns move: begins-begins, begins-keeps, begins-turns,
/// keeps-keeps, keeps-turns, turns-turns.
const rhythmTexts = [
  'Astrolojide ikiniz de başlatan burçlardan. İlk adım için sıraya girebilirsiniz.',
  'Astrolojide biriniz başlatan, öteki sürdüren burçlardan. Biri yolu açar, öteki yolda tutar.',
  'Astrolojide biriniz başlatan, öteki uyum sağlayan burçlardan. Biri yönü söyler, öteki yolu kolaylar.',
  'Astrolojide ikiniz de sürdüren burçlardan. Başladığınız şeyi bırakmamak ortak yanınız sayılır.',
  'Astrolojide biriniz sürdüren, öteki uyum sağlayan burçlardan. Biri planı tutar, öteki plana pencere açar.',
  'Astrolojide ikiniz de uyum sağlayan burçlardan. Plan değişince eğlence başlar.',
];

/// By the elements of the two moons, in the order of [pairTitles].
const moonTexts = [
  'Ay burçlarınız ateşten. Astrolojide ateş hareketle dinlenir: ikinize de küçük bir macera yakışır.',
  'Astrolojide biriniz ateş, öteki toprak Ay\'ından: biri dışarı çıkıp açılır, öteki evde toparlanır.',
  'Astrolojide biriniz ateş, öteki hava Ay\'ından: biri hareket ederek, öteki konuşarak açılır.',
  'Astrolojide biriniz ateş, öteki su Ay\'ından: biri hemen anlatır, öteki önce biraz sessizlik ister.',
  'Ay burçlarınız topraktan. Astrolojide toprak tanıdık şeylerle dinlenir: aynı kafe, aynı masa.',
  'Astrolojide biriniz toprak, öteki hava Ay\'ından: birine sakin bir köşe, ötekine iyi bir sohbet iyi gelir.',
  'Astrolojide biriniz toprak, öteki su Ay\'ından: biri iş görerek, öteki yanında durarak destek olur.',
  'Ay burçlarınız havadan. Astrolojide hava konuşarak dinlenir: uzun bir telefon ikinize de yeter.',
  'Astrolojide biriniz hava, öteki su Ay\'ından: biri anlatarak, öteki sarılarak rahatlar.',
  'Ay burçlarınız sudan. Astrolojide su sessizlikle dinlenir: yan yana susmak da sohbettir.',
];

/// What the twelve houses stand for, said of the other.
const theirTopics = [
  'Kendisi',
  'Değerleri',
  'İletişim',
  'Yuva',
  'Keyif',
  'Düzen',
  'İlişkiler',
  'Güven',
  'Keşif',
  'Hedefleri',
  'Arkadaşları',
  'Dinlenme',
];

/// Something small for the other: [house - 1][variant].
const gestures = [
  [
    'Bugün onda güzel bulduğun bir şeyi ona söyle.',
    'Ona "sen olmasan bunu kim yapardı?" dediğin bir şeyi hatırlat.',
    'Onun çok sevdiğin bir fotoğrafını ona gönder.',
  ],
  [
    'Ondan öğrendiğin bir şeyi ona söyle.',
    'Sevdiği küçük bir tadı ona götür ya da tarif et.',
    'Sana verdiği, hâlâ sakladığın bir şeyi ona göster.',
  ],
  [
    'Ona bugün tek soruluk bir mesaj at: "Bugün seni ne güldürdü?"',
    'Sana onu hatırlatan bir şarkıyı ona gönder.',
    'Yarım kalan bir sohbetinizi kaldığı yerden aç.',
  ],
  [
    'Ona sevdiği bir anısını sor, sonuna kadar dinle.',
    'Birlikte yediğiniz bir yemeği ona hatırlat.',
    'Ona evin en sevdiği köşesini sor.',
  ],
  [
    'Ona komik bir şey gönder, açıklama yazma.',
    'Birlikte en çok güldüğünüz anı ona hatırlat.',
    'Ona en sevdiği oyunu sor.',
  ],
  [
    'Bugün onun küçük bir işini kolaylaştır.',
    'Ona "bugün elimden gelen bir şey var mı?" diye sor.',
    'Onun hep yaptığı bir iş için ona teşekkür et.',
  ],
  [
    'Bugün kararı ona bırak: film, yemek ya da yol.',
    'Ona "sen ne düşünüyorsun?" diye sor, araya girmeden dinle.',
    'Ona birlikte iyi yaptığınız bir şeyi söyle.',
  ],
  [
    'Bir şeyi ondan sır gibi iste: en sevdiği şarkının hikâyesini.',
    'Ona güvendiğin bir konuda fikrini sor.',
    'Ona içinde kalan bir teşekkürü söyle.',
  ],
  [
    'Ona "şu an nerede olmak isterdin?" diye sor.',
    'Birlikte gitmek istediğiniz bir yerin fotoğrafını ona gönder.',
    'Ona son öğrendiği ilginç şeyi sor.',
  ],
  [
    'Ona başardığı bir şeyi hatırlat, unutmuş olabilir.',
    'Ona bu aralar neyle uğraştığını sor.',
    'Emek verdiği bir işi başkasının yanında öv.',
  ],
  [
    'Ona ikinizin de tanıdığı birinden güzel bir haber ver.',
    'Birlikte yapılacak küçük bir plan öner, tarihi o seçsin.',
    'Onun sevdiğin bir huyunu ortak bir tanıdığınıza anlat.',
  ],
  [
    'Bugün ona yalnızca "aklımdasın" yaz, cevap bekleme.',
    'Onunla beş dakika hiçbir şey yapmadan yan yana otur.',
    'Ona sakin bir şarkı gönder, akşam dinlesin.',
  ],
];
