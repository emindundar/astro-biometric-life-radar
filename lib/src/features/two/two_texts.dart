/// The rules of docs/content-rules.md apply: two people are alike or
/// different, never right or wrong for each other. The words must fit a
/// mother, a friend and a partner alike.
library;

/// By the elements of the two suns, in the order fire, earth, air, water:
/// fire-fire, fire-earth, fire-air, fire-water, earth-earth, ...
const pairTitles = [
  (
    name: 'Şenlik ateşi',
    line: 'İki ateş yan yana: biri söylese öteki çoktan yola çıkmış.',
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
  'Astrolojide ikiniz de başlatan burçlardansınız. İlk adım için sıraya girebilirsiniz.',
  'Astrolojide biriniz başlatan, öteki sürdüren burçlardan. Biri yolu açar, öteki yolda tutar.',
  'Astrolojide biriniz başlatan, öteki uyum sağlayan burçlardan. Biri yönü söyler, öteki yolu kolaylar.',
  'Astrolojide ikiniz de sürdüren burçlardansınız. Karar verdiğiniz şey kolay kolay yarım kalmaz.',
  'Astrolojide biriniz sürdüren, öteki uyum sağlayan burçlardan. Biri planı tutar, öteki plana pencere açar.',
  'Astrolojide ikiniz de uyum sağlayan burçlardansınız. Plan değişince eğlence başlar.',
];

/// By the elements of the two moons, in the order of [pairTitles].
const moonTexts = [
  'Ay burçlarınız ateşten. Astrolojide ateş hareketle dinlenir: ikinize de küçük bir macera yakışır.',
  'Biriniz ateş, öteki toprak Ay\'ından. Biri dışarı çıkıp açılır, öteki evde toparlanır.',
  'Biriniz ateş, öteki hava Ay\'ından. Biri hareket ederek, öteki konuşarak açılır.',
  'Biriniz ateş, öteki su Ay\'ından. Biri hemen anlatır, öteki önce biraz sessizlik ister.',
  'Ay burçlarınız topraktan. Astrolojide toprak tanıdık şeylerle dinlenir: aynı kafe, aynı masa.',
  'Biriniz toprak, öteki hava Ay\'ından. Birine sakin bir köşe, ötekine iyi bir sohbet iyi gelir.',
  'Biriniz toprak, öteki su Ay\'ından. Biri iş görerek, öteki yanında durarak destek olur.',
  'Ay burçlarınız havadan. Astrolojide hava konuşarak dinlenir: uzun bir telefon ikinize de yeter.',
  'Biriniz hava, öteki su Ay\'ından. Biri anlatarak, öteki sarılarak rahatlar.',
  'Ay burçlarınız sudan. Astrolojide su sessizlikle dinlenir: yan yana susmak da sohbettir.',
];

/// Something small for the other: [house - 1][variant].
const gestures = [
  [
    'Bugün onda güzel bulduğun bir şeyi ona söyle.',
    'Ona "sen olmasan bunu kim yapardı?" dediğin bir şeyi hatırlat.',
    'Çok sevdiğin bir fotoğrafını ona gönder.',
  ],
  [
    'Ondan öğrendiğin bir şeyi ona söyle.',
    'Sevdiği küçük bir tadı ona götür ya da tarif et.',
    'Sana verdiği bir şeyi hâlâ sakladığını söyle.',
  ],
  [
    'Ona bugün tek soruluk bir mesaj at: "Bugün seni ne güldürdü?"',
    'Aklına onu getiren bir şarkıyı ona gönder.',
    'Yarım kalan bir sohbetinizi kaldığı yerden aç.',
  ],
  [
    'Ona çocukluğundan bir anı sor, sonuna kadar dinle.',
    'Birlikte yediğiniz bir yemeği ona hatırlat.',
    'Ona evin en sevdiği köşesini sor.',
  ],
  [
    'Ona komik bir şey gönder, açıklama yazma.',
    'Birlikte en çok güldüğünüz anı ona hatırlat.',
    'Ona çocukken hangi oyunda iyi olduğunu sor.',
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
    'Ona uzun zamandır söylemek istediğin bir teşekkürü et.',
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
    'Ona ortak bir arkadaşınızdan güzel bir haber ver.',
    'Birlikte yapılacak küçük bir plan öner, tarihi o seçsin.',
    'Onu aynı şeye güldüğünüz birine anlat.',
  ],
  [
    'Bugün ona yalnızca "aklımdasın" yaz, cevap bekleme.',
    'Onunla beş dakika hiçbir şey yapmadan otur ya da telefonda sus.',
    'Ona sakin bir şarkı gönder, dinlerken seni düşünsün.',
  ],
];
