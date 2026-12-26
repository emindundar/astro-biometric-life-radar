import 'moon_days.dart';

const freshWords =
    'Yeni ay astrolojide başlangıç sayılır: gökyüzü karanlık, sayfa boş.';

const fullWords =
    'Dolunay astrolojide görünürlük sayılır: büyüyen şey ortaya çıkar.';

const quarterWords =
    'Ay\'ın yarısı aydınlık. Astrolojide yolun ortasında bir durup bakma sayılır.';

const eclipseNames = {
  Eclipse.sun: 'Güneş tutulması',
  Eclipse.moon: 'Ay tutulması',
  Eclipse.faint: 'yarı gölge Ay tutulması',
};

const eclipseWords = {
  Eclipse.sun:
      'O gün dünyanın bir yerinde Güneş tutulması var. Şehrinden görünüyorsa, '
      'yaklaşınca Gökyüzü takviminde yazar. Güneş\'e gözlüksüz bakılmaz.',
  Eclipse.moon:
      'Dünyanın bir yerinde Ay tutulması da görünüyor. Şehrinden görünüyorsa, '
      'yaklaşınca Gökyüzü takviminde yazar.',
  Eclipse.faint:
      'O sırada yarı gölge tutulması da var: Ay yalnızca hafifçe soluklaşır, '
      'göz çoğu zaman fark etmez.',
};

const pauseWords =
    'Bu saatlerde Ay, burcundan çıkana kadar başka bir gezegenle açı yapmıyor. '
    'Astrolojide yeni bir şey başlatmak yerine elindekini bitirme zamanı sayılır.';

const freshHouses = [
  'Kendine küçük bir söz ver. Aynadaki hâline iyi davranmakla başla.',
  'Değer verdiğin bir şeye yer aç. Sevdiğin bir eşyayı elden geçir.',
  'Aklındaki soruyu birine sor. Yeni bir konunun ilk sayfasını aç.',
  'Evde bir köşeyi yenile. Bir çiçek ya da bir lamba bile yeter.',
  'Bir şeyi yalnızca keyif için yap. Sonucu kimseye göstermen gerekmez.',
  'Gününe küçük bir alışkanlık ekle. Beş dakikalık bir şey seç.',
  'Birine ilk mesajı sen at. Birlikte yapılacak bir plan öner.',
  'İçinde tuttuğun bir şeyi güvendiğin birine anlat ya da deftere yaz.',
  'Gitmek istediğin yerin adını yaz. Bugün oradan bir şarkı dinle.',
  'Hedefini tek cümleyle yaz. Görebileceğin bir yere as.',
  'Bir topluluğa göz at. Aynı şeyi seven insanlar arıyor olabilirsin.',
  'Kendine sessiz bir akşam ayır. Telefon öteki odada kalabilir.',
];

const fullHouses = [
  'Ne kadar yol geldiğine bak. Bir fotoğraf çek, bugünün hâli kalsın.',
  'Elindekilerin değerini gör. Kullanmadığın bir şeyi birine ver.',
  'Yarım kalan bir konuşmayı tamamla. Bir mesaj yeter.',
  'Evdekilerle bir sofra kur. Eski bir fotoğrafa birlikte bakın.',
  'Yaptığın bir şeyi göster. Alkışı kabul etmek de güzel.',
  'Listenden bir şeyi sil. Bittiğini görmek hafifletir.',
  'Yakınına teşekkür et. Neyi sevdiğini ona söyle.',
  'Taşıdığın bir yükü birine anlat ya da yazıp kaldır.',
  'Öğrendiğin bir şeyi birine anlat. Anlatınca yerine oturur.',
  'Emeğinin görünen yanına bak. Küçük bir kutlama yap.',
  'Arkadaşlarını topla. Ay\'a birlikte bakın.',
  'Erken kapat ışıkları. Ay odana kendi ışığını bıraksın.',
];
