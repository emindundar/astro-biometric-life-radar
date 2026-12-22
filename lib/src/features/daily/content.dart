// Every sentence here is written in advance and must follow
// docs/content-rules.md. Nothing is generated while the app runs.

import 'daily_card.dart';

class Archetype {
  const Archetype(this.name, this.meaning, this.energy);

  final String name;

  /// Says openly what picking the card tells the app.
  final String meaning;
  final Energy energy;
}

/// Two per energy level.
const archetypes = [
  Archetype('Yorgun Gezgin', 'Pilim az', Energy.low),
  Archetype('Sessiz Sanatçı', 'Bugün ağırdan alıyorum', Energy.low),
  Archetype('Sakin Kaptan', 'Fena değilim', Energy.mid),
  Archetype('Meraklı Yolcu', 'İdare ederim', Energy.mid),
  Archetype('Neşeli Kaşif', 'Pilim dolu', Energy.high),
  Archetype('Cesur Dağcı', 'Enerjim yerinde', Energy.high),
];

/// The house in one word: [house - 1].
const topics = [
  'Sen',
  'Değerlerin',
  'İletişim',
  'Yuva',
  'Keyif',
  'Düzen',
  'İlişkiler',
  'Güven',
  'Keşif',
  'Hedefler',
  'Arkadaşlar',
  'Dinlenme',
];

/// What the moon's house stands for: [house - 1][variant].
const skyTexts = [
  [
    'Astrolojide bu ev seni, duruşunu ve ilk izlenimi anlatır.',
    'Bu ev "ben ne istiyorum?" sorusuyla anılır.',
    'Bu ev aynaya bakınca aklından geçen ilk cümleyle anılır.',
    'Astrolojide bu ev yeni başlangıçları ve kendi rengini anlatır.',
  ],
  [
    'Astrolojide bu ev değer verdiğin şeyleri ve konforu anlatır.',
    'Bu ev emeğinin karşılığı ve özgüvenle anılır.',
    'Astrolojide bu ev elindekilerin kıymetini anlatır.',
    'Bu ev dokunmak, tatmak ve yerleşmek gibi sade şeylerle anılır.',
  ],
  [
    'Astrolojide bu ev konuşmayı, mesajları ve yakın çevreyi anlatır.',
    'Bu ev merak, öğrenme ve kısa yollarla anılır.',
    'Astrolojide bu ev kardeşleri, komşuları ve gündelik sohbeti anlatır.',
    'Bu ev notlar, sorular ve yarım kalan cümlelerle anılır.',
  ],
  [
    'Astrolojide bu ev yuvayı, aileyi ve kökleri anlatır.',
    'Bu ev "nerede rahatım?" sorusuyla anılır.',
    'Astrolojide bu ev çocukluk anılarını ve ev kokusunu anlatır.',
    'Bu ev kapıyı kapatınca gelen "oh be" ile anılır.',
  ],
  [
    'Astrolojide bu ev neşeyi, oyunu ve yaratıcılığı anlatır.',
    'Bu ev keyif aldığın şeyler ve kalbinin sesiyle anılır.',
    'Astrolojide bu ev içindeki çocuğu ve sahne ışığını anlatır.',
    'Bu ev kahkaha, renk ve biraz da gösterişle anılır.',
  ],
  [
    'Astrolojide bu ev düzeni ve günlük alışkanlıkları anlatır.',
    'Bu ev küçük işler ve onları toparlama isteğiyle anılır.',
    'Astrolojide bu ev küçük detayları ve işe yarama isteğini anlatır.',
    'Bu ev listeler, çekmeceler ve biten işlerin tadıyla anılır.',
  ],
  [
    'Astrolojide bu ev ikili ilişkileri ve ortaklıkları anlatır.',
    'Bu ev karşındakini duymak ve orta yolu bulmakla anılır.',
    'Astrolojide bu ev "ben" ile "sen" arasındaki dengeyi anlatır.',
    'Bu ev göz göze gelmek ve söz vermekle anılır.',
  ],
  [
    'Astrolojide bu ev derinleşmeyi ve bırakmayı anlatır.',
    'Bu ev güven, paylaşmak ve yenilenmekle anılır.',
    'Astrolojide bu ev görünmeyen bağları ve sırları anlatır.',
    'Bu ev eskiyi bırakıp yer açmakla anılır.',
  ],
  [
    'Astrolojide bu ev ufku, yolu ve büyük resmi anlatır.',
    'Bu ev yeni fikirler ve keşfetme isteğiyle anılır.',
    'Astrolojide bu ev yolculukları, dersleri ve inandığın şeyleri anlatır.',
    'Bu ev haritalar, uzak şehirler ve "ya olursa?" ile anılır.',
  ],
  [
    'Astrolojide bu ev işi, hedefleri ve görünür olmayı anlatır.',
    'Bu ev emek verdiğin yol ve sorumluluklarla anılır.',
    'Astrolojide bu ev adının nasıl anıldığını ve ustalığı anlatır.',
    'Bu ev tırmandığın merdiven ve oradan görünen manzarayla anılır.',
  ],
  [
    'Astrolojide bu ev arkadaşları, ekibi ve umutları anlatır.',
    'Bu ev birlikte yapılan işler ve hayallerle anılır.',
    'Astrolojide bu ev aynı şeye gülen insanları anlatır.',
    'Bu ev kalabalık sofralar ve ortak planlarla anılır.',
  ],
  [
    'Astrolojide bu ev dinlenmeyi ve iç dünyanı anlatır.',
    'Bu ev sessizlik, sezgi ve yalnız kalma isteğiyle anılır.',
    'Astrolojide bu ev rüyaları ve perde arkasını anlatır.',
    'Bu ev gece lambası, sessizlik ve hayallerle anılır.',
  ],
];

/// What to do with it: [house - 1][energy][variant].
const adviceTexts = [
  [
    [
      'Kendini göstermek zorunda değilsin. Bugün tek bir işi bitirmen yeter.',
      'Pilin azken kendine karşı da nazik ol. Bir randevuyu hafifletebilirsin.',
      'Bugün en rahat kıyafetin en doğru kıyafet. Gösteriş yarına kalsın.',
      'Bir isteğe "sonra bakayım" demek de senin hakkın.',
      'Bugün kendini kimseyle kıyaslama. Kendi hızın yeterince iyi.',
      'Aynadaki kendine bir göz kırp. Bugünlük bu kadar hareket yeter.',
    ],
    [
      'Bugün kendin için küçük bir şey seç ve onu takvimine yaz.',
      'Bir isteğini sade bir cümleyle söylemeyi dene.',
      'Bugün bir seçimi başkasına sormadan kendin yap.',
      'Kendini üç kelimeyle anlat. İlk aklına gelenleri yaz.',
      'Saçında, masanda ya da yolunda küçük bir şeyi değiştir.',
      'Sevdiğin bir özelliğini bugün bir işinde bilerek kullan.',
    ],
    [
      'Ertelediğin o ilk adım için güzel bir gün. Küçük başla.',
      'Enerjin yerindeyken fikrini toplantıda ilk sen söyleyebilirsin.',
      'Söz sırası gelmeden elini kaldır. Bugün sesin gür çıkıyor.',
      'Yeni bir şeyi ilk deneyen bugün sen ol.',
      'O fotoğrafı, yazıyı ya da fikri bugün paylaş. Hazır sayılır.',
      'Kendine bir haftalık küçük bir meydan okuma seç ve bugün başlat.',
    ],
  ],
  [
    [
      'Sevdiğin bir içecek ve on dakikalık mola bugün iyi bir plan.',
      'Büyük alışveriş kararlarını dinlenmiş bir güne bırakabilirsin.',
      'Battaniye, yumuşak ışık, sevdiğin bir kupa. Bugünün lüksü bu.',
      'Elindekilerden en sevdiğin üç şeyi say. Yenisi beklesin.',
      'Bugün sepete ekle ama satın alma. Yarın yeniden bakarsın.',
      'Sana iyi gelen bir kokuyu odana davet et.',
    ],
    [
      'Bugün masanı ya da çantanı sana iyi gelecek şekilde düzenle.',
      'İyi yaptığın bir şeyi fark et ve kendine bunu söyle.',
      'Bugün kullandığın bir eşyayı güzelce temizle, yeni gibi olsun.',
      'Dolabın arkasında unuttuğun bir şeyi yeniden kullan.',
      'Sevdiğin bir tarifi bugün küçük bir değişiklikle dene.',
      'Vaktini en çok neye verdiğine bak, bir yarım saati geri al.',
    ],
    [
      'Emek verdiğin bir işi görünür kılmak için bugün bir adım at.',
      'Uzun süredir ertelediğin o düzenlemeyi bugün bitirebilirsin.',
      'Bugün emeğini anlat: ne yaptın, ne işe yaradı, iki cümle.',
      'Elinle bir şey yap: onar, dik, boya ya da pişir.',
      'Kullanmadığın sağlam bir eşyaya bugün yeni bir ev bul.',
      'İyi yaptığın bir şeyi bugün birine öğret.',
    ],
  ],
  [
    [
      'Her mesaja hemen dönmek zorunda değilsin. Önemli olan ikisini seç.',
      'Uzun konuşmaları yarına bırak, bugün kısa cümleler yeter.',
      'Bugün uzun cevap yok. Bir emoji de selam sayılır.',
      'Telefonu yarım saat başka odaya koy, sessizlik konuşsun.',
      'Zor yazışmayı taslakta beklet. Yarın daha kolay okunur.',
      'Bugün anlatan değil dinleyen ol. Daha az yorar.',
    ],
    [
      'Bir süredir yazmadığın birine kısa bir selam gönder.',
      'Bugün yeni bir şey öğrenmek için on beş dakika ayır.',
      'Bugün birine cevabını bilmediğin bir soru sor.',
      'Yeni bir kelime öğren ve gün bitmeden bir cümlede kullan.',
      'Mahallende hiç girmediğin bir dükkâna göz at.',
      'Yarım kalan bir sohbeti "nerede kalmıştık?" diye aç.',
    ],
    [
      'Aklındaki konuyu bugün anlatabilirsin. Önce üç maddeyle yaz.',
      'Enerjini bir sunuma, yazıya ya da güzel bir sohbete harca.',
      'Aklındaki kişiyi bugün ara. Üç dakika yeter.',
      'Fikrini bir peçeteye çiz ve birine göster.',
      'Bugün az konuştuğun bir tanıdığınla iki cümle sohbet et.',
      'Biriken mesajlara yirmi dakika ver ve listeyi sıfırla.',
    ],
  ],
  [
    [
      'Akşamı sade tut. Rahat bir köşe ve erken uyku bugünün hediyesi.',
      'Evdeki işler bekleyebilir. Önce biraz otur.',
      'Bugün evin en rahat köşesi senin. Tabela asabilirsin.',
      'Perdeyi aç ya da kapat, ışığı kendine göre ayarla.',
      'Bugün ev işi yerine ev keyfi. Bulaşık kaçmıyor.',
      'Çocukken sevdiğin bir şarkıyı aç ve öylece dinle.',
    ],
    [
      'Evde tek bir köşeyi toparla, gerisini dert etme.',
      'Ailenden ya da ev bildiğin birinden bugün bir haber al.',
      'Eski bir fotoğrafa bak ve içindeki birine selam yolla.',
      'Bir çiçeği sula ya da pencereyi beş dakika aç.',
      'Evde bir eşyanın yerini değiştir, oda yenilensin.',
      'Ailenden birine çocukluğunu sor. Güzel bir hikâye çıkabilir.',
    ],
    [
      'Evde ertelediğin o küçük tamiratı bugün hallet.',
      'Sevdiklerini bir araya getirecek bir plan yapabilirsin.',
      'Bugün bir çekmeceyi baştan sona boşalt ve yeniden kur.',
      'Evde sevdiğin bir köşe yarat: bir lamba, bir minder yeter.',
      'Aile yemeği için tarihi bugün sen öner.',
      'Duvarda boş duran o yere bugün bir şey as.',
    ],
  ],
  [
    [
      'Keyif bugün küçük olsun: sevdiğin bir şarkı ya da kısa bir dizi.',
      'Üretmek zorunda değilsin. Başkasının yaptığı güzel bir şeyi izle.',
      'Komik bir video, bir kahkaha, tamam. Bugünlük eğlence bu.',
      'Bugün boyama yapar gibi çalış: acele yok, taşmak serbest.',
      'Sevdiğin filmin sevdiğin sahnesini yeniden izle.',
      'Hiçbir işe yaramayan güzel bir şey yap: bulut izle mesela.',
    ],
    [
      'Bugün işin arasına yirmi dakikalık bir keyif molası koy.',
      'Uzun zamandır yapmadığın bir hobine kısa bir uğra.',
      'Bugün bir işi oyuna çevir: süre tut, kendi rekorunu kır.',
      'Bir kâğıda üç dakika boyunca ne gelirse çiz.',
      'Çalma listene hiç bilmediğin bir şarkı ekle.',
      'Bugün renkli bir şey giy ya da tak.',
    ],
    [
      'Yaratıcı işini günün ilk saatlerine al, akışına güven.',
      'Bugün birini güldür. Enerjin bulaşıcı.',
      'Bugün sahne senin. Bir şarkıyı sonuna kadar söyle.',
      'Bu akşam için bir oyun öner, kuralları sen anlat.',
      'Aklındaki o yaratıcı fikre bugün bir isim koy.',
      'Beş dakika dans et. Kimse bakmıyorsa on dakika.',
    ],
  ],
  [
    [
      'Zor işi öğleden sonraya bırak, sabaha kolay bir iş koy.',
      'Listenden iki maddeyi yarına taşı. Bugün o kadarı yeter.',
      'Bugün listeye "liste yapmak" yaz ve üstünü çiz. İlk iş bitti.',
      'Yarım kalan işi yarım bırak, yerini bir notla işaretle.',
      'Bugün en küçük işle başla: bir bardak, bir e-posta, tamam.',
      'Mükemmel olmasın, bitmiş olsun. Bitmese de olur.',
    ],
    [
      'Üç küçük işi peş peşe bitir, sonra kısa bir mola ver.',
      'Yarın sabahını kolaylaştıracak bir şeyi bu akşam hazırla.',
      'Masandaki üç gereksiz şeyi kaldır. Fark edeceksin.',
      'Her gün yaptığın bir işin sırasını bugün değiştir.',
      'İki dakikada bitecek işleri şimdi bitir, liste kısalsın.',
      'Yarının ilk işini bir kâğıda yaz ve masaya bırak.',
    ],
    [
      'Gözünde büyüyen o işe bugün yirmi beş dakika ver.',
      'Enerjin varken düzenini kur, haftanın kalanı rahatlasın.',
      'Bugün tek bir işe kırk dakika ver, kapıyı kapat.',
      'Hep tekrar ettiğin bir işi kolaylaştıracak bir yol bul.',
      'Dosyalarına anlaşılır isimler ver. Gelecek hafta kendine teşekkür edersin.',
      'Haftanın en sıkıcı işini bugün ilk sıraya koy, bitsin gitsin.',
    ],
  ],
  [
    [
      'Hassas konuları dinlenmiş bir güne bırakmak ikinize de iyi gelir.',
      'Bugün anlatmak yerine sessizce yan yana olmak da yeter.',
      'Bugün "yorgunum, yarın konuşalım" demek de yakınlıktır.',
      'Yanındakiyle aynı diziyi izle, yorum yapmak serbest.',
      'Bugün haklı çıkmak zorunda değilsin. Omuz silk, gülümse.',
      'Sevdiğin birinden küçük bir yardım iste.',
    ],
    [
      'Bugün birine "sen ne düşünüyorsun?" diye sor ve sonuna kadar dinle.',
      'Bir anlaşmada küçük bir orta yol öner.',
      'Bugün birine sebepsiz bir iltifat et. Kısa ve gerçek olsun.',
      'Bir işi bölüşmeyi teklif et: sen yıka, o kurulasın.',
      'Konuşurken telefonu ters çevir. Karşındaki fark eder.',
      'Yakınındaki birine gününün en güzel anını sor.',
    ],
    [
      'Birlikte yapmak istediğiniz o şeyi bugün sen teklif et.',
      'İş ortağınla ertelediğin planı masaya koyabilirsin.',
      'Bugün iki kişilik bir plan yap: yer, saat, tamam.',
      'Aklında kalan teşekkürü bugün yüz yüze söyle.',
      'Bir kırgınlığı bugün kısa bir "nasılsın?" ile yumuşat.',
      'Birlikte hiç yapmadığınız bir şeyi bugün deneyin.',
    ],
  ],
  [
    [
      'Derin konular bugün ağır gelebilir. Kendine biraz alan bırak.',
      'Artık kullanmadığın tek bir şeyi elden çıkar, gerisi kalsın.',
      'Bugün her soruya cevap bulmak gerekmiyor. Soru dursun.',
      'Artık bakmadığın bir sohbeti arşivle, yer açılsın.',
      'Bugün bir düşünceni önce defterine yaz, paylaşmak sonra gelir.',
      'Kapıyı kapat, ışığı kıs, on dakika hiçbir şey yapma.',
    ],
    [
      'Aklında dönen konuyu kâğıda dök, sonra defteri kapat.',
      'Güvendiğin birine bugün küçük bir şey anlat.',
      'İstemediğin bir bildirimi bugün temelli kapat.',
      'Çantanı bugün boşalt ve yalnızca lazım olanı geri koy.',
      'Bir alışkanlığına bak: hâlâ işine yarıyor mu?',
      'Ödünç aldığın bir şeyi bugün sahibine ulaştır.',
    ],
    [
      'Dolabını ya da dosyalarını sadeleştir. Hafiflik hissi iyi gelir.',
      'Odak isteyen bir işe bildirimleri kapatıp dal.',
      'Bugün merak ettiğin bir konunun en dibine in.',
      'Eski fotoğraflarına bak ve en güzel onunu favorilere ekle.',
      'Ertelediğin o konuşmaya sakin bir cümleyle başla.',
      'Eski bir projeyi aç: ya bitir ya güzelce kapat.',
    ],
  ],
  [
    [
      'Uzaklara gitmeye gerek yok. Pencereden bakıp hayal kurmak da olur.',
      'Yeni bir şeye başlamak yerine sevdiğin bir kitaba dön.',
      'Koltuktan seyahat: bir şehrin sokaklarını haritada gez.',
      'Bugün bir belgesel açabilirsin. Uyuyakalmak serbest.',
      'Sevdiğin bir tatil fotoğrafını ekranına koy.',
      'Bir sonraki rotanın adını koy. Bugünlük bu kadarı yeter.',
    ],
    [
      'Eve dönerken farklı bir sokaktan geç.',
      'Bugün bildiğinden farklı bir fikri merakla dinle.',
      'Hiç bilmediğin bir ülkenin şarkısını dinle.',
      'Bugün "bilmiyorum, anlatsana" cümlesini bir kez kullan.',
      'Gideceğin yere bir durak önce inip yürü.',
      'Bir kitabın rastgele bir sayfasını aç ve oradan oku.',
    ],
    [
      'Merak ettiğin o kursa ya da geziye bugün göz at.',
      'Büyük resmi bugün çiz: üç ay sonrası için tek bir cümle yaz.',
      'Bugün daha önce hiç gitmediğin bir yere git. Yan mahalle de olur.',
      'Başka dilde beş kelime öğren ve yüksek sesle söyle.',
      'Hafta sonu için küçük bir gezi planla, çantası hafif olsun.',
      'Aklındaki büyük soruyu bugün bilen birine sor.',
    ],
  ],
  [
    [
      'Bugün parlamak zorunda değilsin. En önemli tek işi seç.',
      'Yeni sorumluluk almadan önce bir gece uyumayı seç.',
      'Bugün perde arkasında kal. Işığı başkası taşısın.',
      'Toplantıda not tutan ol, konuşan olmak zorunda değilsin.',
      'Büyük hedefi bugün rafa koy. Tozlanmaz, bekler.',
      'Bitirdiğin bir işe dön bak. Onu oraya sen getirdin.',
    ],
    [
      'Yöneticine ya da ekibine kısa bir durum özeti gönder.',
      'Bu haftaki hedefini tek cümleye indir ve görünür bir yere yaz.',
      'Bugün bir işe "yeterince iyi" de ve teslim et.',
      'Takvimine sadece sana ait bir saat koy.',
      'İşini iyi yapan birine nasıl yaptığını sor.',
      'Geçen ayın üç başarısını yaz. Küçükler de sayılır.',
    ],
    [
      'Yaptığın işi anlatmak için güzel bir gün. Kendini saklama.',
      'Zor görünen o toplantıyı bugün iste, hazırlığın yeter.',
      'Bugün büyük hedefin ilk küçük basamağını çık.',
      'Sorumluluğu sen al: "ben hallederim" de ve hallet.',
      'Özgeçmişine ya da profiline bugün bir satır ekle.',
      'Uzun süredir beklediğin cevabı bugün nazikçe hatırlat.',
    ],
  ],
  [
    [
      'Kalabalık plana "bugün pas" demek de bir cevaptır.',
      'Grup sohbetini sessize al, tek bir arkadaşınla konuş.',
      'Bugün grupta sadece okuyan ol. Kalp bırakman yeter.',
      'Buluşmayı haftaya kaydır. Gerçek arkadaş anlar.',
      'Seni yormayan o arkadaşını düşün. Yazmasan da olur.',
      'Bugün kalabalıkta değil, kenarda oturmak güzel.',
    ],
    [
      'Bir arkadaşına kahve teklif et, plan kısa olsun.',
      'Ekipten birine bugün içten bir teşekkür et.',
      'Bir arkadaşının sevdiği şeyi gördüğünde ona fotoğrafını at.',
      'Eski bir gruba "kim hatırlıyor?" diye bir anı yaz.',
      'Bugün bir arkadaşının işine küçük bir el ver.',
      'İki arkadaşını birbiriyle tanıştırmayı düşün.',
    ],
    [
      'İnsanları bir araya getirme işi bugün sana yakışır.',
      'Hayalini kurduğun bir fikri bugün bir arkadaşına anlat.',
      'Bugün planı sen yap, grup zaten bunu bekliyor.',
      'Uzun süredir görmediğin birine tarih ver, "bir ara" deme.',
      'Ekibini güldürecek küçük bir sürpriz hazırla.',
      'Birlikte yapılacak bir iş için ilk gönüllü sen ol.',
    ],
  ],
  [
    [
      'Bugünün işi dinlenmek. Telefonu bu gece biraz erken bırak.',
      'Sessiz bir yarım saat bugün her plandan değerli.',
      'Bugün erken bitsin. Pijama saatini öne al.',
      'Hiçbir şey planlamamak da bugün için harika bir plan.',
      'Işıkları kıs, sevdiğin bir sesi aç: yağmur, deniz, kedi.',
      'Bugün yavaş yürü, yavaş iç, yavaş cevap ver.',
    ],
    [
      'Kısa bir yürüyüş yap, kulaklıksız olsun.',
      'Yatmadan önce günden aklında kalan bir güzel anı yaz.',
      'Aklındakileri bir kâğıda boşalt, kâğıdı çekmeceye koy.',
      'Gökyüzüne iki dakika bak. Telefonsuz.',
      'Bugün bir işi sessizce, müziksiz yap.',
      'Sabah aklında kalan rüyayı ya da ilk düşünceni yaz.',
    ],
    [
      'Enerjini sessiz bir işe ver: yazmak, düzenlemek, düşünmek.',
      'Kimseye söylemeden birine küçük bir iyilik yap.',
      'Hızını bugün kendine sakla: tek başına uzun bir yürüyüş yap.',
      'Kafandaki dağınık fikirleri tek sayfada topla.',
      'Bugün kimseye anlatmadan güzel bir şey üret.',
      'Yarına kalan bir işi bitir, akşam sana kalsın.',
    ],
  ],
];
