import 'weather.dart';

const skyWords = {
  Sky.clear: 'Gün açık görünüyor, biraz ışık al.',
  Sky.cloudy: 'Bulutlar toplanmış, gün biraz ağırdan alıyor.',
  Sky.fog: 'Sis var, yola biraz erken çık.',
  Sky.rain: 'Bugün yağmur görünüyor, şemsiyeni unutma.',
  Sky.snow: 'Bugün kar görünüyor, sıkı giyin.',
  Sky.storm: 'Bugün fırtına görünüyor, içeride kalmak daha rahat.',
  Sky.hot: 'Bugün hava çok sıcak, gölgeyi seç ve suyunu yanına al.',
  Sky.cold: 'Bugün hava soğuk, atkını al.',
};

const weatherTexts = {
  'Koç': {
    Sky.clear:
        'Hareket etmeden duramayan burçsun: bu havada tempolu bir yürüyüş içindeki ateşe iyi gelir.',
    Sky.cloudy:
        'Kapalı hava Koç\'u sıkar. Kendi güneşini yak: on dakikalık bir hareket yeter.',
    Sky.rain:
        'Yağmur bitsin diye beklemek sana zor. Kapüşonunu çek, kısa bir tur at ya da evde ter at.',
    Sky.snow: 'Kar topunu ilk atan sensin, belli. Eldivenini unutma.',
    Sky.hot: 'Ateş burcuna bir de bu sıcak: tempoyu akşam serinliğine sakla.',
    Sky.cold: 'Soğuk seni durdurmaz, uyandırır. Hızlı yürü, erken var.',
  },
  'Boğa': {
    Sky.clear:
        'Toprak seni çağırıyor: çimene bas, bir bankta otur, güzel bir şey ye.',
    Sky.cloudy:
        'Boğa için ideal bahane: yumuşak bir hırka, güzel bir koku, yavaş bir gün.',
    Sky.rain:
        'Pencere kenarı, sıcak bir fincan ve yağmur sesi. Bu havayı en iyi sen değerlendirirsin.',
    Sky.snow: 'Kar dışarıda güzel, sen içeride. Fırına bir şey at, ev koksun.',
    Sky.hot:
        'Acele etmeyi zaten sevmezsin; bugün hiç etme. Gölge ve soğuk meyve.',
    Sky.cold: 'Kat kat yumuşak giyin. Boğa üşürse keyfi de üşür.',
  },
  'İkizler': {
    Sky.clear:
        'Hava senin elementin ve bugün açık: birini ara, konuşa konuşa yürüyün.',
    Sky.cloudy: 'Dışarısı sessizse sen konuş. Uzun bir telefon günü kurtarır.',
    Sky.rain:
        'Yağmur altında kısa mesajlar, uzun sohbetler. Bir kafede camın yanı tam senlik.',
    Sky.snow: 'İlk kar fotoğrafını herkese gönderecek olan sensin. Gönder.',
    Sky.hot: 'Aklın hızlı, hava ağır. Serin bir köşede tek konuya bak.',
    Sky.cold: 'Ellerin cebinde kalsın, mesajı sesli at.',
  },
  'Yengeç': {
    Sky.clear:
        'Kabuğundan çıkmak için güzel hava. Deniz ya da su kenarı varsa oraya yürü.',
    Sky.cloudy:
        'Kapalı hava içini de kapatabilir. Işığı aç, sevdiğin birini çağır.',
    Sky.rain:
        'Su burcusun, yağmurla aran iyi. Çorba, battaniye ve eski bir film.',
    Sky.snow: 'Karlı gün yuva günüdür. Sevdiklerin evde mi, bir sor.',
    Sky.hot: 'Suya yakın dur: serin bir duş, bol su, kalın perde.',
    Sky.cold: 'Sıcak tuttuğun herkes kadar kendini de sar.',
  },
  'Aslan': {
    Sky.clear:
        'Güneş senin gezegenin ve bugün ortada. Yüzünü ona dön, biraz parla.',
    Sky.cloudy: 'Güneş saklanınca iş sana düşer. Canlı bir renk giy.',
    Sky.rain: 'Yağmurda bile bir sahne var: en güzel şemsiyenle çık.',
    Sky.snow: 'Beyaz zeminde renkli bir atkı. Herkes sana bakar, bırak baksın.',
    Sky.hot: 'Aslan güneşi sever ama öğlen onunla yarışma. Akşam çık.',
    Sky.cold: 'Yelen kalın olsun. Sıcak bir gülüş de yanında gelsin.',
  },
  'Başak': {
    Sky.clear:
        'Yürüyüşünü plana yaz, yoksa liste seni içeride tutar. Yirmi dakika yeter.',
    Sky.cloudy: 'Dikkat dağıtacak güneş yok. Ertelediğin düzeni bugün kur.',
    Sky.rain:
        'Yedek çorabı bile olan sensin. Bugün çantana iki şemsiye koy, biri lazım olur.',
    Sky.snow: 'Kaymayan ayakkabı, erken çıkış. Kar sana sürpriz yapamaz.',
    Sky.hot: 'Su şişeni doldur, işleri sabaha topla, öğleni boş bırak.',
    Sky.cold: 'Kat kat giyinmenin de bir yöntemi var, en iyisini sen bilirsin.',
  },
  'Terazi': {
    Sky.clear:
        'Güzel ışık, güzel sokak, yanında güzel bir insan. Bu havayı ikiye böl.',
    Sky.cloudy:
        'Yumuşak ışıkta her şey daha zarif. Bir sergi, bir vitrin, bir kahve.',
    Sky.rain:
        'Islak sokaklar ve müzik: bugün film gibi. Şemsiyeni biriyle paylaş.',
    Sky.snow:
        'Manzara senin sevdiğin gibi: sade ve parlak. Biriyle birlikte bak.',
    Sky.hot: 'Keten, gölge ve buzlu bir içecek. Zarafet sıcakta da olur.',
    Sky.cold: 'Atkın kabanına uysun, keyfin de yerine gelsin.',
  },
  'Akrep': {
    Sky.clear:
        'Işık bugün seni de buluyor. Kalabalığa girmeden, sakin bir yoldan yürü.',
    Sky.cloudy: 'Loş hava tam senlik. Derin bir kitap, sessiz bir köşe.',
    Sky.rain: 'Su burcusun; yağmurda düşünmek sana iyi gelir. Kulaklığını al.',
    Sky.snow: 'Karın sessizliği sana benziyor. Gece bir kez dışarı bak.',
    Sky.hot: 'Sıcak sinir eder. Önemli konuşmayı serin saate bırak.',
    Sky.cold: 'Dışın serin, için sıcak. Bugün hava da senin gibi.',
  },
  'Yay': {
    Sky.clear: 'Bu havada evde kalmak sana ceza. Bilmediğin bir sokağa sap.',
    Sky.cloudy: 'Ufuk kapalıysa haritayı aç, bir sonraki yolu seç.',
    Sky.rain: 'Yağmur da maceradır; yeter ki ayakkabın su almasın.',
    Sky.snow: 'Kar yeni bir ülke gibi. İlk ayak izini sen bırak.',
    Sky.hot: 'Yola gün doğarken ya da batarken çık. Suyun yanında olsun.',
    Sky.cold: 'Soğuk seni yıldırmaz: kısa bir keşif, sonra sıcak çikolata.',
  },
  'Oğlak': {
    Sky.clear:
        'Bitirmeden çıkmam deme. Yirmi dakikalık yürüyüş de işin parçası.',
    Sky.cloudy: 'Ciddi hava, ciddi iş. Bitirince kendine küçük bir ödül koy.',
    Sky.rain: 'Yağmur programını bozmaz, yalnızca on dakika erken çıkarır.',
    Sky.snow: 'Dağ keçisi kardan korkmaz ama sağlam botunu giyer.',
    Sky.hot: 'Ağır işi sabaha al. Sıcakta inat, verim getirmez.',
    Sky.cold: 'Kışın çocuğusun, soğuğu tanırsın. Yine de eldivenini al.',
  },
  'Kova': {
    Sky.clear:
        'Fikirlerin açık havada daha iyi uçuyor. Telefonsuz bir tur dene.',
    Sky.cloudy: 'Bulutlara bak: herkes gri görür, sen şekil görürsün.',
    Sky.rain:
        'Herkes koşarken yavaş yürü ya da hiç çıkma. İkisi de sana yakışır.',
    Sky.snow: 'Kardan adam yapacaksan tuhaf bir şey olsun. Kardan Pilo mesela.',
    Sky.hot:
        'Serin bir yer bul: kütüphane, müze ya da arkadaşının klimalı evi.',
    Sky.cold: 'İki farklı çorap giy; hem sıcak hem senlik.',
  },
  'Balık': {
    Sky.clear:
        'Su kenarı varsa oraya git. Yoksa bir ağacın altı da hayal kurmaya yeter.',
    Sky.cloudy: 'Bulutlu gün hayal günüdür. Müziğini seç, dalıp git.',
    Sky.rain: 'Balık yağmuru sever. Camda damlaları izle, aklına geleni yaz.',
    Sky.snow: 'Dünya masala döndü. Beş dakika hiçbir şey yapmadan bak.',
    Sky.hot: 'Suya ihtiyacın var: serin bir duş, büyük bir bardak su.',
    Sky.cold: 'Kalın çorap, sıcak içecek, yumuşak bir şarkı.',
  },
};
