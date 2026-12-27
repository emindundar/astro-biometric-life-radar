import '../../ui/explain.dart';
import '../chart/natal_chart.dart';

enum Term {
  planet(
    'Gezegen',
    'Astrolojide Güneş ve Ay da gezegen sayılır. Her biri senin bir yanını '
        'anlatır: Venüs sevgini, Mars harekete geçişini.',
    'Harita buradan okunur: gezegen neyi, burç nasıl olduğunu, ev hayatının '
        'neresinde göründüğünü söyler.',
  ),
  sign(
    'Burç',
    'Gezegenlerin gökyüzünde izlediği yol on iki eşit parçaya bölünür. Her '
        'parçaya bir burç denir.',
    'Burç, bir gezegenin nasıl davrandığını anlatır: hızlı mı, sakin mi, '
        'meraklı mı?',
  ),
  degree(
    'Derece ve dakika',
    'Her burç 30 derecedir, her derece 60 dakikaya bölünür. "Boğa 29° 31\'" '
        'demek, gezegen Boğa\'nın neredeyse sonunda demek.',
    'İki gezegenin birbirine ne kadar yakın durduğu bu sayılardan anlaşılır.',
  ),
  house(
    'Ev',
    'Doğduğun anda gökyüzü on iki parçaya bölünür, her birine ev denir. Evler doğum saatine ve şehrine göre değişir.',
    'Ev, bir gezegenin hayatının hangi alanında göründüğünü anlatır: işte mi, yuvanda mı, arkadaşların arasında mı?',
  ),
  houseStart(
    'Ev başlangıcı',
    'Bir evin başladığı derecedir. Evler eşit büyüklükte olmayabilir, bu '
        'normaldir.',
    'Evin başladığı burç, o konulara hangi tavırla yaklaştığını anlatır.',
  ),
  angle(
    'Açı',
    'İki gezegenin gökyüzünde birbirinden kaç derece ayrı durduğudur. Bazılarının adı vardır: kavuşum 0, altmışlık 60, kare 90, üçgen 120, karşıt 180 derece.',
    'Açı, iki yanının birbiriyle nasıl konuştuğunu anlatır. Kavuşumda ikisi birlikte hareket eder. Üçgen ve altmışlık kolay anlaşır. Kare birbirini dürter, karşıt karşılıklı tartar. Zor açı kötü demek değildir, seni harekete geçiren yer sayılır.',
  ),
  orb(
    'Açı payı',
    'Açılar nadiren tam olur. Pay, tam açıdan ne kadar uzak olduğunu söyler.',
    'Pay küçüldükçe açı daha belirgin sayılır: 1 derece pay, 6 derece paydan '
        'daha güçlü okunur.',
  ),
  rising(
    'Yükselen',
    'Doğduğun anda doğu ufkundan çıkan burçtur. Aşağı yukarı iki saatte bir '
        'değişir, bu yüzden doğum saati gerekir.',
    'İnsanların sende ilk gördüğünü anlatır. Evler de buradan sayılır.',
  ),
  top(
    'Tepe noktası',
    'Burçların gökyüzündeki yolu, sen doğarken tam güneyde bu noktadan geçiyordu. Güneş de her gün öğle vakti o yöndedir. Onuncu ev buradan başlar.',
    'Herkesin gördüğü yanını ve iş hayatında neye yöneldiğini anlatır.',
  ),
  chiron(
    'Şiron',
    'Çoğunlukla Satürn ile Uranüs arasında dolaşan küçük bir cisimdir. '
        '1977\'de bulundu.',
    'Hassas olduğun bir konuyu ve orada öğrendiklerinle başkalarına nasıl yol '
        'gösterebildiğini anlatır.',
  ),
  node(
    'Ay düğümleri',
    'Gezegen değil, Ay\'ın yolunun Güneş\'in yolunu kestiği iki noktadır. '
        'Tutulmalar onların yakınında olur.',
    'Güney düğümü kolayına geleni, kuzey düğümü alıştıkça büyüdüğün yönü '
        'anlatır.',
  ),
  element(
    'Element',
    'On iki burç dört kümede toplanır: ateş, toprak, hava ve su.',
    'Ateş hevesle, toprak elle tutulanla, hava sözle, su duyguyla anlatılır. '
        'Haritanda hangisi çoksa o dil sana daha tanıdık sayılır.',
  ),
  retro(
    'Retro',
    'Dünya ve gezegenler Güneş\'in çevresini farklı hızda dolanır. Bu yüzden bir gezegen bazen geri gidiyormuş gibi görünür; aslında yönünü değiştirmez.',
    'Eski bir konuya dönme ve yeniden bakma zamanı sayılır. Kötü gün demek değildir.',
  ),
  touch(
    'Haritana dokunan gezegen',
    'Gökyüzünde ilerleyen bir gezegenin, sen doğarken bir gezegenin durduğu yere açı yapmasıdır. Açı, ikisinin arasındaki belli bir uzaklıktır. Astrologlar buna transit der.',
    'Günlük yorumun ve zaman çarkı bununla çalışır. Yanında yazan derece, tam açıya ne kadar uzak olduğunu söyler. Ay\'ın dokunuşu bir gün kadar, Satürn\'ünki haftalar, bazen aylar sürer.',
  ),
  moonSign(
    'Ay\'ın burcu',
    'Ay, on iki burcu yaklaşık yirmi yedi günde dolaşır. Bir burçta aşağı '
        'yukarı iki buçuk gün kalır.',
    'Bugünkü Ay günün duygusunu anlatır ve herkes için aynıdır. Doğduğun '
        'andaki Ay ise senin neyle rahatladığını anlatır.',
  ),
  method(
    'Nasıl hesapladık?',
    'Evleri bölmenin birkaç yolu var; biz en yaygın olanı, Placidus\'u '
        'kullanıyoruz. Burçları mevsimlere göre sayıyoruz: Koç, ilkbaharın ilk '
        'günü başlar. Buna tropikal denir. Ay düğümünün ortalama değil, o '
        'andaki gerçek yerini yazıyoruz.',
    'Başka bir uygulama farklı ev gösterirse nedeni çoğunlukla budur.',
  ),
  path(
    'Burçların yolu',
    'Güneş, Ay ve gezegenler gökyüzünde hep aynı yolda ilerler. Bu yol on iki '
        'eşit parçadır, her parçası bir burçtur. Bir yarısı ufkun üstünde, '
        'öteki yarısı ayağının altındadır.',
    'Doğudan çıkan parça o anın yükselen burcudur. Gökyüzündeki yıldızlar aynı '
        'adı taşır ama biraz kaymıştır: burçlar mevsimle sayılır, yıldızlar '
        'binlerce yılda yavaşça yer değiştirir.',
  ),
  phase(
    'Yeni ay ve dolunay',
    'Yeni ayda Ay, Güneş\'le aynı yöndedir ve görünmez. Dolunayda tam karşısındadır, bütün yüzü aydınlıktır. Aradaki yarım aylara ilk dördün ve son dördün denir.',
    'Yeni ay niyet etme, dolunay elindekini görme ve bitirme zamanı sayılır. Haritanda düştüğü ev, konusunu söyler.',
  ),
  pause(
    'Boşluktaki Ay',
    'Ay aşağı yukarı iki buçuk günde bir burç değiştirir. Bulunduğu burçtaki son açısından yeni burca geçene kadar olan saatlere boşluk denir.',
    'Yeni bir şey başlatmak yerine elindekini bitirme zamanı sayılır.',
  ),
  eclipse(
    'Tutulma',
    'Güneş, Dünya ve Ay aynı çizgiye gelince birinin gölgesi ötekine düşer.',
    'Bir konunun altını çizen gün sayılır. Hesaplanabilen bir gökyüzü olayıdır, '
        'korkulacak bir işaret değildir.',
  );

  const Term(this.title, this.what, this.why);

  final String title, what, why;

  Meaning get meaning => told();

  Meaning told({String? title, String? yours}) =>
      (title: title ?? this.title, what: what, why: why, yours: yours);
}

Meaning houseTold(BirthData birth, {String? title, String? yours}) {
  final told = Term.house.told(title: title, yours: yours);
  if (birth.minutes != null) return told;
  return (
    title: told.title,
    what:
        'Astrolojide hayat on iki konuya bölünür, her birine ev denir. Evler '
        'aslında doğum saatine göre çizilir. Saatin olmadığı için Güneş '
        'burcunu birinci ev sayıp sırayla ilerliyoruz.',
    why: told.why,
    yours: told.yours,
  );
}

const manners = {
  'Koç': 'hızlı ve doğrudan',
  'Boğa': 'sakince ve sabırla',
  'İkizler': 'merakla ve konuşarak',
  'Yengeç': 'hissederek ve koruyarak',
  'Aslan': 'cömertçe ve içtenlikle',
  'Başak': 'dikkatle ve düzenleyerek',
  'Terazi': 'dengeyi arayarak',
  'Akrep': 'derine inerek',
  'Yay': 'uzağa bakarak ve keyifle',
  'Oğlak': 'plan yaparak ve emek vererek',
  'Kova': 'yenilik arayarak ve kendi bildiğin gibi',
  'Balık': 'sezerek ve akışa bırakarak',
};
