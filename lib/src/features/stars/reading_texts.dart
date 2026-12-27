import 'reading.dart';

const moverNames = {
  Mover.moon: 'Ay',
  Mover.sun: 'Güneş',
  Mover.mercury: 'Merkür',
  Mover.venus: 'Venüs',
  Mover.mars: 'Mars',
  Mover.jupiter: 'Jüpiter',
  Mover.saturn: 'Satürn',
};

const pointNames = {
  Point.sun: 'Güneş\'inle',
  Point.moon: 'Ay\'ınla',
  Point.mercury: 'Merkür\'ünle',
  Point.venus: 'Venüs\'ünle',
  Point.mars: 'Mars\'ınla',
  Point.rising: 'yükselen burcunla',
};

const angleWords = {
  0: 'buluşuyor',
  60: 'uyumlu bir açı yapıyor',
  90: 'sert bir açı yapıyor',
  120: 'çok uyumlu bir açı yapıyor',
  180: 'karşı karşıya geliyor',
};

const eveWords = {
  0: 'buluşuyor',
  60: 'sohbet ediyor',
  90: 'atışıyor',
  120: 'çok iyi anlaşıyor',
  180: 'karşı karşıya geliyor',
};

const quietDays = [
  (
    title: 'Bugün sıra sende',
    text:
        'Kendinle baş başa bir gün. Ne giyeceğine de ne yiyeceğine de bugün önce sen karar ver.',
  ),
  (
    title: 'Bugün elindekinin tadını çıkar',
    text:
        'Yeni bir şey aramak yerine sahip olduğun güzel bir şeyi yeniden kullan.',
  ),
  (
    title: 'Bugün iki satır yaz',
    text:
        'Kısa mesajlar, kısa yollar, küçük meraklar günü. Aklına gelen kişiye bir selam gönder.',
  ),
  (
    title: 'Bugün evin tadını çıkar',
    text:
        'Yuvana dönmek iyi geliyor. Bir köşeyi gönlüne göre düzenle, orada otur.',
  ),
  (
    title: 'Bugün biraz oyna',
    text:
        'Ciddi olman gerekmiyor. Bir şarkı aç, bir şey çiz, gülmek için bahane bul.',
  ),
  (
    title: 'Bugün küçük düzenlemeler günü',
    text:
        'Bir çekmece, bir liste, bir alışkanlık. Küçük bir düzen bütün güne nefes aldırır.',
  ),
  (
    title: 'Bugün iki kişilik düşün',
    text:
        'Birlikte yapılan şey daha tatlı. Birine "beraber yapalım mı?" diye sor.',
  ),
  (
    title: 'Bugün derin sular sakin',
    text:
        'Güvendiğin biriyle gerçek bir sohbet ya da kendinle dürüst beş dakika iyi gelir.',
  ),
  (
    title: 'Bugün pencereyi aç',
    text:
        'Başka bir semt, başka bir müzik, başka bir fikir. Bir alışkanlığını ucundan değiştir.',
  ),
  (
    title: 'Bugün hedefine bir adım',
    text: 'Uzak bir hedefin en küçük basamağını bul. Bugün yalnızca ona bas.',
  ),
  (
    title: 'Bugün kalabalık iyi geliyor',
    text:
        'Arkadaş, ekip, komşu: birinin yanında olmak fikrini de keyfini de büyütür.',
  ),
  (
    title: 'Bugün biraz kabuğuna çekil',
    text:
        'Sessizlik de bir plandır. Bir saatini kimseye söz vermeden kendine sakla.',
  ),
  (
    title: 'Bugün aynaya göz kırp',
    text:
        'Kendinde sevdiğin bir şeyi bugün saklama. Kimsenin onayını beklemene gerek yok.',
  ),
  (
    title: 'Bugün azıyla da güzel',
    text: 'Küçük bir keyfi uzat: çayı yavaş iç, şarkıyı sonuna kadar dinle.',
  ),
  (
    title: 'Bugün kulağın açık olsun',
    text:
        'Yolda, sırada, evde duyduğun küçük bir söz aklına güzel bir fikir düşürebilir.',
  ),
  (
    title: 'Bugün köklerine selam',
    text:
        'Aileden kalma bir tarif, bir söz, bir şarkı. Bugün birini yeniden yaşat.',
  ),
  (
    title: 'Bugün hevesin yol göstersin',
    text: 'Sonucunu düşünmeden, yalnızca hoşuna gittiği için bir şey yap.',
  ),
  (
    title: 'Bugün bir pürüzü gider',
    text: 'Her gün takıldığın küçük bir şey var ya, bugün onu düzelt.',
  ),
  (
    title: 'Bugün ortayı bul',
    text:
        'İki istek arasında kalırsan ikisinden de biraz al. Yarı yol da yoldur.',
  ),
  (
    title: 'Bugün bir düğümü gevşet',
    text:
        'Hepsini çözmen gerekmez. İçinde tuttuğun bir şeyi kendine açıkça söyle, yeter.',
  ),
  (
    title: 'Bugün uzağa bak',
    text:
        'Merak ettiğin bir yer ya da konu hakkında on dakika oku, gerisi hayal gücünde.',
  ),
  (
    title: 'Bugün emeğin görünsün',
    text: 'Yaptığın bir işi küçümseme. Biri sorarsa "ben yaptım" de.',
  ),
  (
    title: 'Bugün ortak bir plan kur',
    text:
        'Bir arkadaşınla küçük bir şey ayarla. Günü belli olsun, gerisi kendiliğinden gelir.',
  ),
  (
    title: 'Bugün sesi biraz kıs',
    text:
        'Dışarısı biraz beklesin. Yarım kalan bir hayali kaldığın yerden sürdür.',
  ),
];

const titles = {
  Mover.sun: [
    [
      'Işık bugün sende',
      'Bugün görünür olmak kolay',
      'Kendin gibi parla',
      'Bugün sahne açık',
      'Rengin bugün belli oluyor',
      'Bugün kendi yolun aydınlık',
    ],
    [
      'Bugün iki istek arasındasın',
      'Işık biraz gözünü alıyor',
      'Kendini kanıtlaman gerekmiyor',
      'Bugün parlamak zorunda değilsin',
      'Gölgede durmak da olur',
      'Bugün kendine karşı yumuşak ol',
    ],
  ],
  Mover.mercury: [
    [
      'Sözün bugün yerini buluyor',
      'Aklın bugün pırıl pırıl',
      'Doğru cümle dilinin ucunda',
      'Bugün fikirler sıraya girdi',
      'Merakın bugün iyi bir rehber',
      'Bugün anlatmak da dinlemek de kolay',
    ],
    [
      'Bugün kelimeler takılabilir',
      'Göndermeden bir kez daha oku',
      'Aklında çok sekme açık',
      'Bugün acele cevap verme',
      'Bugün lafın kısası iyi',
      'Aklın bugün daldan dala',
    ],
  ],
  Mover.venus: [
    [
      'Bugün gönlün hoş',
      'Güzel şeylere gözün açık',
      'Bugün sevilmek kolay',
      'Bugün tatlı dil sende',
      'İçin bugün yumuşacık',
      'Bugün güzelliğe yer var',
    ],
    [
      'Bugün gönlün kararsız',
      'Gönlün biraz nazlı',
      'Keyfine biraz yer aç',
      'Bugün gönlün ağırdan alıyor',
      'Hoşuna gitmeyeni zorlama',
      'Bugün sevgiyi açık söyle',
    ],
  ],
  Mover.mars: [
    [
      'Bugün ilk adım senden',
      'Motorun ısındı',
      'Ertelediğin şeyin günü olabilir',
      'Bugün ayakların hızlı',
      'Cesaretin bugün elinin altında',
      'Bugün başlamak kolay',
    ],
    [
      'Bugün fitilin kısa',
      'Bugün acele kapıda',
      'Enerjin yer arıyor',
      'Bugün önce bir nefes',
      'Gazı bırak, yol kaçmıyor',
      'Bugün hızını sen ayarla',
    ],
  ],
  Mover.jupiter: [
    [
      'Bugün ufkun geniş',
      'Bir kapı aralanıyor gibi',
      'Büyük düşünmek yakışıyor',
    ],
    [
      'Bugün her şeye evet deme',
      'Hevesin takviminden büyük',
      'Azı karar, çoğu yorar',
    ],
  ],
  Mover.saturn: [
    [
      'Yavaş ama sağlam bir gün',
      'Emeğin kök salıyor',
      'Bugün sabır senin yanında',
    ],
    [
      'Bugün yükünü ikiye böl',
      'Kendine fazla sert olma',
      'Sınır çizmek de bir cevaptır',
    ],
  ],
};

const moonTitles = {
  Point.sun: [
    [
      'Aklın ve kalbin aynı tarafta',
      'Bugün kendine yakınsın',
      'İçinden geleni yap',
      'Rahat ettiğin yerde açılıyorsun',
    ],
    [
      'Aklın başka, kalbin başka',
      'Bugün kendine de bir "nasılsın" de',
      'Bugün kendine de yer ayır',
      'Söyle, tahmin etmesinler',
    ],
  ],
  Point.moon: [
    [
      'Bugün kendi ritmindesin',
      'İlk hissine kulak ver',
      'Tanıdık şeyler iyi geliyor',
      'Bugün kalpten kalbe konuş',
    ],
    [
      'Bugün biraz alıngansın',
      'Kalabalıktan küçük bir kaçış',
      'Eski bir duygu selam verebilir',
      'Bugün dinlenmek de iş sayılır',
    ],
  ],
  Point.mercury: [
    [
      'O mesajı yazmanın günü',
      'Bir fikrini anlat, büyüsün',
      'Merakın uyandı',
      'Bugün iyi bir dinleyicisin',
    ],
    [
      'Bir kez daha sor',
      'Kafandakini kâğıda dök',
      'Cevap akşama kalabilir',
      'Sesinin tonu da konuşuyor',
    ],
  ],
  Point.venus: [
    [
      'Güzele gözün açık',
      'Küçük bir jest günü',
      'Yüzünü güldürene vakit ayır',
      'Zevkin bugün yerinde',
    ],
    [
      'İlgi istediğini söyle',
      'Sepet bir gece beklesin',
      'Küçük kırgınlığı küçükken söyle',
      'Bugün kıyas yok',
    ],
  ],
  Point.mars: [
    [
      'Bugün hemen başlıyorsun',
      'Küçük bir cesaret günü',
      'Yürü, fikir kendi gelir',
      'Bugün bir el uzat',
    ],
    [
      'Önce ona kadar say',
      'Aslında ne istiyorsun?',
      'Yarışa girmeden de olur',
      'Çık, biraz yürü',
    ],
  ],
  Point.rising: [
    [
      'Yeni biriyle konuşmak kolay',
      'İçin dışın bir',
      'İlk selam senden',
      'Küçük bir özen, büyük fark',
    ],
    [
      'Ufak bir gülümseme yeter',
      'Doğrusunu birine söyle',
      'Bir kişi anlasa yeter',
      'Aynaya takılma',
    ],
  ],
};

const moonMeetings = {
  Point.sun: [
    [
      'İstediğin şeyle hissettiğin şey aynı tarafa bakıyor. Kararsız kaldığın küçük bir konu varsa bugün kolay çözülür.',
      'Kendinle aran iyi. Bugün seni sen yapan bir şeye yarım saat ayır.',
      'İçinden geleni yapmak bugün daha doğal. Kimseye açıklama yapman gerekmiyor.',
      'Yanında rahat ettiğin insanlarla bugün daha da açılırsın.',
    ],
    [
      'Aklın bir şey istiyor, kalbin başka bir şey. İkisini de dinle, seçmeyi akşama bırakabilirsin.',
      'Bugün "iyiyim" deyip geçmek yerine nasıl olduğuna gerçekten bak.',
      'Herkesi memnun etmeye çalışırsan günün sonunda sana yer kalmaz.',
      'İstediğin şeyi söylemeden anlaşılmayı bekliyor olabilirsin. Söylemek daha kısa yol.',
    ],
  ],
  Point.moon: [
    [
      'Bugün kendi ritminle günün ritmi uyuşuyor. Sana iyi gelen küçük alışkanlığı atlama.',
      'Sezgilerin bugün daha duyulur. İlk hissini bir kenara yaz, akşam bak.',
      'Tanıdık şeyler iyi geliyor: aynı fincan, aynı şarkı, aynı insan.',
      'Bugün birine "nasılsın?" diye sorarsan gerçek cevabı da duyarsın.',
    ],
    [
      'Bugün küçük bir söz normalden fazla dokunabilir. Cevap vermeden önce bir bardak su iç.',
      'Kalabalık bugün çabuk yorabilir. Kendine kaçacak küçük bir köşe ayır.',
      'Eski bir duygu kapıyı çalabilir. İçeri almak zorunda değilsin, selam vermen yeter.',
      'Bugün dinlenmek de yapılacaklar listesine yazılır.',
    ],
  ],
  Point.mercury: [
    [
      'Hissettiğini kelimeye dökmek bugün kolay. Ertelediğin o mesajı yazmak için iyi bir gün.',
      'Aklın da kalbin de aynı masada. Bugün bir fikrini birine anlat, büyüsün.',
      'Merakın uyanık. Uzun zamandır "bir ara bakarım" dediğin şeye bugün bak.',
      'Bugün iyi dinliyorsun. Birine gününün nasıl geçtiğini sor.',
    ],
    [
      'Bugün duyduğunla söylenen aynı olmayabilir. "Şunu mu demek istedin?" cümlesi işini kolaylaştırır.',
      'Aklın aynı düşüncenin etrafında dönebilir. Kâğıda yazınca küçülür.',
      'Hemen cevap vermek zorunda değilsin. "Akşama yazarım" da bir cevaptır.',
      'Bugün ses tonuna dikkat et; ne söylediğin kadar nasıl söylediğin de duyulur.',
    ],
  ],
  Point.venus: [
    [
      'Güzel olana gözün daha açık. Kendine bir çiçek al ya da çayını en sevdiğin fincandan iç.',
      'Bugün sevgini göstermek kolay. Küçük bir jest uzun bir konuşmadan daha iyi gelir.',
      'Yanında yüzünün güldüğü biri varsa bugün ona biraz vakit ayır.',
      'Zevkin bugün yerinde: bir köşeyi düzenle, bir kıyafeti yeniden dene.',
    ],
    [
      'Bugün kimin ne kadar ilgi gösterdiğini tartabilirsin. İlgi istediğini söylemek daha tatlı bir yol.',
      'Canın bir şey almak isteyebilir. Sepette bir gece beklesin.',
      'Küçük bir kırgınlığı küçükken söyle; büyüyünce anlatması zorlaşıyor.',
      'Bugün kendini kimseyle kıyaslama; herkesin nazlı bir günü olur.',
    ],
  ],
  Point.mars: [
    [
      'Canın istediği anda başlıyorsun. Bugün o hızı sevdiğin bir işe ver.',
      'Bugün cesaretini duygularından alıyorsun. Küçük bir ilk adım için güzel bir gün.',
      'Bedenin hareket istiyor; yürürken gelen fikirler otururken gelenlerden iyi olabilir.',
      'Bugün "ben yaparım" demek içinden geliyor. Birine el uzat.',
    ],
    [
      'Bugün çabuk parlayabilirsin. Yazdığın mesajı göndermeden önce ona kadar say.',
      'Sabırsızlığın aslında bir isteği gösteriyor. Ne istediğini bulursan öfke küçülür.',
      'Bugün yarışa girmeden de kazanabilirsin. Bazı tartışmaları kapıda bırak.',
      'İçin sıkıştıysa çık, biraz yürü; ortam değişince konu da değişir.',
    ],
  ],
  Point.rising: [
    [
      'Bugün insanlara daha yakın görünüyorsun. Yeni biriyle konuşmak kolay.',
      'Yüzünde ne varsa içinde de o var; bu doğallık sana yakışıyor.',
      'Bugün girdiğin ortam sana çabuk ısınır. İlk selamı sen ver.',
      'Kendine küçük bir özen göster; bugün hemen belli oluyor.',
    ],
    [
      'Bugün olduğundan sert ya da dalgın görünebilirsin. Ufak bir gülümseme yanlış anlamayı önler.',
      'İçin başka, yüzün başka söyleyebilir. Yakın olduğun birine doğrusunu anlat.',
      'Bugün herkesin seni anlamasını bekleme; bir kişi yeter.',
      'Aynadaki hâline takılma, ışık bugün kötü olabilir.',
    ],
  ],
};

const meetings = {
  Mover.sun: [
    [
      'Yılın sana göz kırptığı günlerden biri. Seni anlatan bir işi bugün öne al.',
      'Bir yanın görünmek, bir yanın saklanmak istiyor. İkisine de yer aç: önce işini göster, sonra kabuğuna çekil.',
    ],
    [
      'Dışarıdaki günle içindeki hava uyuşuyor. Sana iyi gelen insanı bugün ara.',
      'Gün senden hız, için senden şefkat istiyor. Araya on dakikalık sessizlik koy.',
    ],
    [
      'Anlattıkların bugün daha çok dinleniyor. Fikrini kısa tut, etkisi uzun sürsün.',
      'Haklı olmakla anlaşılmak bugün ayrı şeyler olabilir. İkincisini seç.',
    ],
    [
      'Zarafetin bugün göz alıyor. Bir davete evet demek ya da birini davet etmek için güzel gün.',
      'Beğenilme isteğin biraz yüksek. Önce sen beğen: aynadakine bir iltifat et.',
    ],
    [
      'İraden ve gücün aynı yöne bakıyor. Zor sandığın işin ilk on dakikasını bugün yap.',
      'Bugün her şey yarış gibi gelebilir. Hızını seç, rakibini değil.',
    ],
    [
      'İlk izlenimin bugün güçlü. Yeni bir yer, yeni bir yüz için uygun bir gün.',
      'Başkalarının bakışı bugün ağır gelebilir. Kendi gözünle bakmayı unutma.',
    ],
  ],
  Mover.mercury: [
    [
      'Kendini anlatmak kolay. Uzun zamandır kafanda taşıdığın fikri bugün bir cümleye indir.',
      'Kendini anlatırken lafı uzatabilirsin. En önemli cümleyi en başa koy.',
    ],
    [
      'Duygularının adını koyabiliyorsun. Günlüğe üç satır yazmak bile iyi gelir.',
      'Kafan kalbini açıklamaya çalışıyor. Bugün açıklama değil, biraz zaman gerekiyor.',
    ],
    [
      'Aklın kendi dilini konuşuyor. Yazmak, öğrenmek, plan yapmak için parlak bir gün.',
      'Aynı anda üç şey düşünüyorsun. Birini bitir, ötekiler kendiliğinden sıraya girer.',
    ],
    [
      'Tatlı dilin bugün kapı açar. Teşekkür etmeyi ertelediğin biri varsa tam zamanı.',
      'Şakan yanlış anlaşılabilir. Sevgini açık açık söyle.',
    ],
    [
      'Düşünmekle yapmak arasındaki mesafe kısaldı. Karar verip hemen küçük bir adım at.',
      'Sözlerin bugün keskin çıkabilir. Doğruyu söyle ama yumuşak bir dille.',
    ],
    [
      'Sohbetin aranıyor. Bugün birine merak ettiğin bir şeyi sor.',
      'Yanlış anlaşılmaya açık bir gün. Önemli konuyu yazışarak değil, konuşarak çöz.',
    ],
  ],
  Mover.venus: [
    [
      'Kendini sevdirmek için çaba harcamıyorsun, oluyor. Sevdiğin bir şeyi bugün kendine çok görme.',
      'Keyifle iş arasında kalabilirsin. Önce kısa bir iş, sonra uzun bir keyif.',
    ],
    [
      'Yumuşak bir gün. Sevdiklerinle sofraya oturmak, eski fotoğraflara bakmak iyi gelir.',
      'Sevgi görmek istiyorsun ama söylemiyorsun. Küçük bir "sana ihtiyacım var" yeter.',
    ],
    [
      'Cümlelerin bugün şiir gibi. Bir mesajın birinin gününü güzelleştirebilir.',
      'Hoş olsun diye sustuğun bir konu var mı? Nazikçe söylenebilir.',
    ],
    [
      'Ne sevdiğini iyi biliyorsun. Bir şeyi güzelleştir: odanı, saçını, akşamını.',
      'Neyi sevdiğin değişiyor olabilir. Eski zevklerine veda etmek zorunda değilsin, yenisine yer aç.',
    ],
    [
      'Çekimin yüksek. Hoşlandığın şeye, kişiye ya da işe doğru küçük bir adım at.',
      'İstemekle nazlanmak arasında gidip gelebilirsin. Karşındaki akıl okuyamaz, ipucu ver.',
    ],
    [
      'Bugün göze hoş geliyorsun. Uzun zamandır ertelediğin buluşma için güzel gün.',
      'Herkese hoş görünmek yorar. Bugün birkaç kişiyi seç.',
    ],
  ],
  Mover.mars: [
    [
      'İçinde bir motor çalışıyor. Hafta boyunca ertelediğin işi bugün ilk sıraya koy.',
      'Gücün var ama yönü dağınık. Tek hedef seç, kalanı yarına.',
    ],
    [
      'Hislerin seni harekete geçiriyor. Sevdiğin biri için bir şey yap, sana da iyi gelir.',
      'Kırılınca sesin yükselebilir. Önce kırıldığını söyle, gerisi yumuşar.',
    ],
    [
      'Aklın hızlı, cevabın hazır. Pazarlık ya da zor bir konuşma için cesaretin yerinde.',
      'Bugün söze erken girebilirsin. Üç saniye beklemek süper güçtür.',
    ],
    [
      'Kalbin cesur. İlk mesajı atan sen olabilirsin.',
      'Tutkunla sabrın çekişiyor. İlgini, üstüne gitmeden de gösterebilirsin.',
    ],
    [
      'Ateşin bugün tam kıvamında. Dans, koşu, tempolu yürüyüş: birini seç.',
      'Her engelin üstüne gitmek isteyebilirsin. Yanından dolaşmak daha çabuk.',
    ],
    [
      'Kararlı görünüyorsun. Bir planı başlatmak için ilk sözü sen al.',
      'Duruşun olduğundan sert görünebilir. Omuzlarını indir, sesini biraz yumuşat.',
    ],
  ],
  Mover.jupiter: [
    [
      'Özgüvenin büyüyor. "Bana göre değil" dediğin bir şeye bir kez daha bak.',
      'Kendini her işe yetişir sanabilirsin. Büyük sözden önce takvime bak.',
    ],
    [
      'İçin ferah. Bolluk bazen kalabalık bir sofradır, birini çağır.',
      'Duygular bugün kocaman. Büyüklüğüne değil, ne anlattığına bak.',
    ],
    [
      'Fikirlerin büyüyor. Öğrenmek istediğin konunun ilk sayfasını bugün aç.',
      'Ayrıntı gözden kaçabilir. Büyük resme bak ama tarihi iki kez kontrol et.',
    ],
    [
      'Gönlün cömert. Bir iltifat, bir davet, küçük bir sürpriz: bugün birini yap.',
      'Güzel olan her şeyi istemek serbest, hepsini bugün almak gerekmiyor.',
    ],
    [
      'Cesaretin büyüyor. Uzun süredir düşündüğün işin küçük bir denemesini yap.',
      'Fazla hızlanmak kolay. Yarısında dur, nefes al, sonra karar ver.',
    ],
    [
      'Kapılar senin için biraz daha aralık. Yeni bir ortama girmekten çekinme.',
      'Kendini olduğundan büyük anlatmana gerek yok; olduğun hâlin yetiyor.',
    ],
  ],
  Mover.saturn: [
    [
      'Emeğin görünür bir şekle giriyor. Bugün küçük ama kalıcı bir adım at.',
      'Kendine karne veriyorsun. Bugün eksikleri değil, bitirdiklerini say.',
    ],
    [
      'Duyguların sakin ve sağlam. Zor bir konuyu konuşmak için olgun bir gün.',
      'Biraz yalnız hissedebilirsin. Birinin seni aramasını bekleme, sen ara.',
    ],
    [
      'Odaklanman güçlü. Dikkat isteyen işi bugün yap, sıkıcı evrak bile kolaylaşır.',
      'Aklın en zor ihtimale gidiyor. Yanına bir de en kolay ihtimali yaz.',
    ],
    [
      'Sevgide güven öne çıkıyor. Verdiğin küçük sözü tutmak bugün çok şey anlatır.',
      'Sevgin temkinli. Yavaş olması, az olduğu anlamına gelmez.',
    ],
    [
      'Gücünü ölçülü kullanıyorsun. Uzun işin zor parçası bugün için uygun.',
      'Gaza ve frene aynı anda basıyorsun. Birini bırakmak için kısa bir mola ver.',
    ],
    [
      'İnsanlar bugün sana güveniyor. Söz verirken tutabileceğini seç.',
      'Bugün mesafeli görünebilirsin. Sınırın kalsın, kapın aralık dursun.',
    ],
  ],
};

const moonDays = {
  'Koç': [
    'Gün hızlı başlar; herkes biraz sabırsız, biraz daha cesur.',
    'Bugün işler konuşularak değil, başlanarak ilerliyor.',
    'Sıra beklemek bugün herkese uzun gelir; ilk giden sen olabilirsin.',
    'Bugün canlı bir gün; oyunlar kızışır, adımlar sıklaşır.',
  ],
  'Boğa': [
    'Gün ağırdan alır; güzel yemek, yumuşak battaniye ve acelesizlik.',
    'Bugün tadını çıkarmak acele etmekten önce geliyor.',
    'Bugün sağlam ve tanıdık olan kazanır: bildiğin yol, bildiğin lezzet.',
    'Bugün eller işin içinde olunca kafa da dinlenir.',
  ],
  'İkizler': [
    'Gün konuşkandır; haberler, mesajlar ve yarım kalan kahveler.',
    'Bugün sorular cevaplardan daha eğlenceli.',
    'Bugün konu konuyu açar; kısa bir selam uzun bir sohbete dönebilir.',
    'Bugün merak kapıda; küçük bir bilgi bütün gün seninle gezer.',
  ],
  'Yengeç': [
    'Gün eve çağırır; aile, anılar ve sıcak bir şeyler.',
    'Bugün insanlar kabuğuna yakın durur; yumuşak bir ses çok iş görür.',
    'Bugün eski bir şarkı ya da koku seni çocukluğuna götürebilir.',
    'Bugün kimin sana iyi geldiği daha kolay anlaşılır.',
  ],
  'Aslan': [
    'Gün sahne ister; şakalar büyür, iltifatlar yerini bulur.',
    'Bugün herkes biraz görülmek ister; içten bir alkış bol bol dağıtılır.',
    'Bugün renkler canlı, sesler gür; saklanmak zor.',
    'Bugün cömertlik havada; paylaşılan şey büyür.',
  ],
  'Başak': [
    'Gün düzen sever; küçük bir çekmeceyi toplamak bile ferahlatır.',
    'Bugün göz ayrıntıya takılır; ufak bir düzeltme büyük rahatlık verir.',
    'Bugün işe yarayan güzel olandan önce gelir.',
    'Bugün liste yapmak bile insana iyi gelir.',
  ],
  'Terazi': [
    'Gün denge arar; gönül almak ve güzel giyinmek kolaylaşır.',
    'Bugün iki taraf da haklı görünebilir; karar biraz uzar.',
    'Bugün nezaket kapı açar, kabalık daha çok göze batar.',
    'Bugün yan yana olmak tek başına olmaktan kolay.',
  ],
  'Akrep': [
    'Gün derine iner; yüzeysel sohbet az, gerçek konuşma çok.',
    'Bugün söylenmeyen, söylenenden çok merak edilir.',
    'Bugün yarım ilgi kimseye yetmez; neye bakılıyorsa sonuna kadar bakılır.',
    'Bugün sırlar iyi saklanır, güven yavaş verilir.',
  ],
  'Yay': [
    'Gün uzakları çağırır; yeni bir yol, yeni bir fikir, bolca kahkaha.',
    'Bugün ufuk geniş; ayrıntılar biraz kaçabilir.',
    'Bugün açık sözlülük yayılıyor; şakası da gerçeği de dobra.',
    'Bugün aynı sokaktan başka bir gözle geçmek bile gezi sayılır.',
  ],
  'Oğlak': [
    'Gün ciddidir; yapılacaklar listesi bugün bir başka keyifli.',
    'Bugün söz az, iş çok.',
    'Bugün sabır elden bırakılmaz; yavaş çıkılan yokuş da çıkılır.',
    'Bugün verilen sözler hatırlanır; sade ve net olan işe yarar.',
  ],
  'Kova': [
    'Gün alışılmışın dışında; tuhaf fikirler ve eski arkadaşlar öne çıkar.',
    'Bugün kuralın nedeni sorulur; cevap yoksa yenisi denenir.',
    'Bugün kalabalığın içinde kendi köşesinde durmak da hoş.',
    'Bugün en iyi fikir en beklenmedik kişiden gelebilir.',
  ],
  'Balık': [
    'Gün hayal kurar; müzik, su sesi ve biraz dalgınlık.',
    'Bugün sınırlar yumuşar; başkasının neşesi de derdi de çabuk bulaşır.',
    'Bugün saat biraz esner; dalıp gitmek serbest.',
    'Bugün bir film ya da bir ezgi uzun bir konuşmanın yerini tutar.',
  ],
};

String moonDay(String sign, DateTime day) {
  final choices = moonDays[sign]!;
  return choices[DateTime.utc(
        day.year,
        day.month,
        day.day,
      ).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay %
      choices.length];
}

const loveTexts = [
  'Çekim sende. Kendin gibi olduğun hâlin en hoş hâlin.',
  'Sevgi bugünlerde elle tutulur şeylerde: birlikte yemek, el emeği, güven.',
  'Aşk sohbetle büyüyor. Uzun mesajlar, kısa yürüyüşler.',
  'Gönlün evde. Tanıdık bir kapıdan giren sevgi daha sıcak geliyor.',
  'Flört havası var. Oyun, müzik ve gülmek yakınlaştırıyor.',
  'Sevgi ayrıntıda saklı: çayını nasıl içtiğini hatırlayan biri gibi.',
  'İkili ilişkiler öne çıkıyor. Bir kararı birlikte vermek yakınlaştırır.',
  'Yüzeyden derine iniyorsun. Güvendiğin kişiye bir sırrını açabilirsin.',
  'Farklı bir dünyadan biri ya da birlikte görülecek yeni bir yer ilgini çekiyor.',
  'Sevgide emek ve saygı ön planda. Güvenilen kişi olmak istiyorsun.',
  'Arkadaşlıktan doğan yakınlık öne çıkıyor. İyi anlaştığın birine biraz daha vakit ayır.',
  'Sessiz sevgi zamanı. Söylemeden yapılan küçük iyilikler çok şey anlatır.',
];

const workTexts = [
  'Fikirlerini kendi ağzınla anlat; bugünlerde en iyi anlatan sensin.',
  'Aklın emeğinin değerinde. Neleri başardığını yazmak için uygun bir zaman.',
  'Yazışma, konuşma, öğrenme zamanı. Kısa notlar sana çok iş kazandırır.',
  'Evden ya da sessiz bir köşeden daha iyi düşünüyorsun.',
  'Yaratıcı fikirler geliyor. Sıkıcı işe bile bir oyun katabilirsin.',
  'Liste yapma zamanı. Küçük düzeltmeler büyük ferahlık veriyor.',
  'İkinci bir göz iyi geliyor. İşini birine okut, birlikte düşünün.',
  'Araştırma zamanı. Kimsenin bakmadığı dosyada iyi bir ipucu olabilir.',
  'Ufkun geniş. Bir kurs, bir kitap ya da başka bir şehir ilgini çekebilir.',
  'Sözün iş yerinde daha çok duyuluyor. Hedefini bir cümleyle anlat.',
  'Ekip işi zamanı. Fikrin tek başına iyi, kalabalıkta harika olabilir.',
  'Perde arkasında çalışmak iyi geliyor. Göstermeden önce demlensin.',
];

const driveTexts = [
  'Gücün kendini gösteriyor. Başlatan sen oluyorsun.',
  'Gücün birikime gidiyor. Yavaş yavaş, elle tutulur bir şey ortaya çıkar.',
  'Enerjin dilinde ve ayaklarında. Kısa yollar, hızlı cevaplar.',
  'Enerjin evin içinde. Eşya yeri değiştirmek bile iyi gelir.',
  'Oyun havası var. Yarış, dans, hobi: keyif aldığın birini seç.',
  'Gücün günlük işlere akıyor. Küçük bir düzen kurarsan uzun sürer.',
  'Enerjin başkalarıyla yükseliyor. Yürüyüşe yanında biriyle çık.',
  'Derinden gelen bir güç var. Yarım kalmış bir şeyi kökünden çöz.',
  'Yerinde duramıyorsun. Yeni bir rota, yeni bir semt dene.',
  'Hırsın tatlı dozda. Basamakları birer birer çık.',
  'Kalabalıkla hareket iyi geliyor. Bir ekibe katıl ya da ekip kur.',
  'Gücün içeride toplanıyor. Bu dönemde mola vermek de hazırlığın parçası.',
];

typedef SignTexts = ({
  String core,
  String gift,
  String knot,
  List<String> energy,
  String moon,
  String rising,
  String mercury,
  String venus,
  String mars,
});

const signTexts = <String, SignTexts>{
  'Koç': (
    core:
        'Başlatan kişisin. Beklemek sana göre değil; düşünürken bile yola çıkmış olursun.',
    gift: 'Cesaret. Kimse kıpırdamazken ilk adımı sen atarsın.',
    knot: 'Başladığın her şeyi bitirmek. Hevesin en çok ortada azalır.',
    energy: [
      'Koç durmayı sevmez ama bugün kıvılcımını sakla. Tek küçük iş, sonra mola.',
      'Koç hızın yerinde ama gaza sonuna kadar basman gerekmiyor. Bir işi bitir, ötekine sonra geç.',
      'Koç ateşi tam yanmış. Kısa bir koşu, zor bir ilk adım, cesur bir mesaj: seç birini.',
    ],
    moon:
        'Duyguların çabuk parlar, çabuk geçer. Kırıldığında hemen söylemek seni rahatlatır.',
    rising:
        'İnsanlar seni ilk gördüğünde canlı, açık sözlü ve biraz aceleci bulur.',
    mercury:
        'Hızlı düşünür, lafı dolandırmazsın. İlk fikrin çoğu zaman en canlı fikrindir.',
    venus:
        'Severken beklemezsin. Kovalamaca hoşuna gider, ilk mesajı atmaktan çekinmezsin.',
    mars: 'Bir anda harekete geçersin. Kısa ve yoğun işler sana göre.',
  ),
  'Boğa': (
    core:
        'Sağlam olanı seversin. Acele etmezsin; güzel bir şeyin zamanla olduğunu bilirsin.',
    gift: 'Sabır. Herkes vazgeçtiğinde sen hâlâ oradasın.',
    knot: 'Değişiklik. Rahat ettiğin yerden kalkmak sana zor gelir.',
    energy: [
      'Boğa dinlenmeyi en iyi bilen burçtur. Yumuşak bir köşe ve sevdiğin tat bugün yeter.',
      'Boğa adımıyla git: yavaş, düzgün, keyifli. Bir işi güzelce bitir.',
      'Boğa gücü uzun yol içindir. Bugün elinle yapacağın, sonucunu göreceğin bir işe giriş.',
    ],
    moon:
        'Huzuru tanıdık şeylerde bulursun. Güzel bir koku, sakin bir ev duygunu toparlar.',
    rising: 'İnsanlar seni ilk gördüğünde sakin, güven veren ve zevkli bulur.',
    mercury:
        'Yavaş düşünür, kolay unutmazsın. Kararın geç gelir ama sağlam gelir.',
    venus:
        'Sevgini dokunarak, besleyerek, yanında durarak gösterirsin. Sadakat senin dilin.',
    mars: 'Zor kızar, zor durursun. Bir işe girişince ritmini kimse bozamaz.',
  ),
  'İkizler': (
    core:
        'Merakın hiç bitmez. Bir günde üç ayrı konuya dalar, üçünden de keyif alırsın.',
    gift: 'Bağ kurmak. Herkesle konuşacak bir konu bulursun.',
    knot: 'Tek şeyde kalmak. Yeni bir sekme açmak sana hep cazip gelir.',
    energy: [
      'İkizler aklı yorgunken de konuşur. Bugün bir saat bildirimleri sustur, kafan dinlensin.',
      'İkizler merakını tek konuya ver. Kısa bir sohbet, kısa bir okuma güne yeter.',
      'İkizler aklı kıvılcım saçıyor. Ara, yaz, sor, tanış: bugün fikir insanlardan geliyor.',
    ],
    moon:
        'Hissettiğini konuşarak anlarsın. Anlatacak biri bulunca içindeki hava açılır.',
    rising: 'İnsanlar seni ilk gördüğünde konuşkan, genç ve hareketli bulur.',
    mercury:
        'Aklın kendi evinde: çabuk kavrar, bağlantı kurar, güzel anlatırsın.',
    venus:
        'Önce sohbete âşık olursun. Seni güldüren, merak ettiren kişi kazanır.',
    mars:
        'Aynı anda iki iş yaparsın. Sıkılınca hız kesmez, konu değiştirirsin.',
  ),
  'Yengeç': (
    core:
        'Kalbinle hatırlarsın. Sevdiklerin için kurduğun yuva, gittiğin her yere gelir.',
    gift: 'Şefkat. Birinin iyi olmadığını o söylemeden anlarsın.',
    knot: 'Kırıldığını söylemek. Kabuğuna çekilip fark edilmeyi beklersin.',
    energy: [
      'Yengeç yorulunca kabuğunu arar. Bugün eve erken dön, sıcak bir şey iç.',
      'Yengeç kalbi bugün dengede. Sevdiğin birine kısa bir "aklıma geldin" yaz.',
      'Yengeç enerjisi sevdiklerine akar. Sofra kur, birini topla, evi şenlendir.',
    ],
    moon:
        'Ay burada kendi evindedir: duyguların derin, hafızan uzun, sezgin güçlü.',
    rising:
        'İnsanlar seni ilk gördüğünde yumuşak, koruyucu ve biraz çekingen bulur.',
    mercury:
        'Duygunla düşünür, anıyla öğrenirsin. Birinin sesindeki değişimi hemen duyarsın.',
    venus:
        'Severken bakar, büyütür, korursun. Güven duyduğunda kalbin tamamen açılır.',
    mars:
        'Doğrudan gitmez, yan yan yaklaşırsın. Sevdiklerin söz konusuysa kimse durduramaz.',
  ),
  'Aslan': (
    core:
        'Bulunduğun odayı ısıtırsın. Sevilmek ve takdir edilmek seni gerçekten büyütür.',
    gift: 'Cömertlik. Işığını kimseden esirgemezsin.',
    knot: 'Fark edilmediğini hissetmek. Sessizce kırılır, belli etmezsin.',
    energy: [
      'Aslan da kestirir. Bugün sahne beklesin, sen güneşli bir köşede dinlen.',
      'Aslan ışığın bugün yumuşak. Birine içten bir iltifat et, ikinize de iyi gelir.',
      'Aslan sahneye hazır. Fikrini göster, giyin, gül, öne çık: bugün ışık yakışıyor.',
    ],
    moon:
        'Duygularını büyük yaşarsın. İçten bir "iyi ki varsın" sana güneş gibi gelir.',
    rising:
        'İnsanlar seni ilk gördüğünde sıcak, gururlu ve dikkat çekici bulur.',
    mercury:
        'Hikâye anlatır gibi konuşursun. Fikrinin arkasında durmayı seversin.',
    venus:
        'Aşkı kutlarsın: jestler, sürprizler, büyük sözler. Sen de biraz şımartılmak istersin.',
    mars:
        'Gururun seni harekete geçirir. İzleyen biri varsa daha da iyisini yaparsın.',
  ),
  'Başak': (
    core:
        'Ayrıntıyı görürsün. Dünyayı küçük düzeltmelerle güzelleştiren kişisin.',
    gift: 'Özen. Dokunduğun iş senden sonra daha iyi çalışır.',
    knot:
        'Kendine "oldu" demek. Yüzde doksan beşi görmez, kalan beşe takılırsın.',
    energy: [
      'Başak yorgunken bile düzeltir. Bugün "bu hâliyle güzel" de ve bırak.',
      'Başak düzeni bugün tatlı. Tek bir çekmece, tek bir liste, sonra çay.',
      'Başak aklı tam vites. Ertelenen işleri sırala ve ilk üçünün üstünü çiz.',
    ],
    moon:
        'Endişelenince iş yaparsın. Ortalığı toplamak bazen içini toplamaktır.',
    rising:
        'İnsanlar seni ilk gördüğünde derli toplu, dikkatli ve alçak gönüllü bulur.',
    mercury:
        'Aklın burada çok rahat: ayırır, düzenler, en pratik yolu bulursun.',
    venus:
        'Sevgini yararlı olarak gösterirsin. Birinin kahvesini nasıl içtiğini unutmazsın.',
    mars: 'Planlı çalışır, düzgün bitirirsin. Dağınık işler seni çabuk yorar.',
  ),
  'Terazi': (
    core:
        'Güzellik ve denge ararsın. İki tarafı da anlayan, ortamı yumuşatan kişisin.',
    gift: 'Zarafet. Zor bir cümleyi bile incitmeden söylersin.',
    knot: 'Karar vermek. Herkesi düşünürken kendi isteğin sona kalır.',
    energy: [
      'Terazi herkese yetişmeye çalışır. Bugün bir "hayır" de, dengen yerine gelsin.',
      'Terazi bugün tam ortada. Güzel bir müzik, hoş bir sohbet, acele yok.',
      'Terazi enerjisi insanlarla açılır. Buluş, barıştır, güzelleştir; planı sen kur.',
    ],
    moon:
        'Huzursuz ortam seni hemen etkiler. Güzel bir oda, nazik bir ses içini düzeltir.',
    rising: 'İnsanlar seni ilk gördüğünde zarif, uyumlu ve hoş sohbet bulur.',
    mercury:
        'Her konunun iki yüzünü görürsün. Fikrini sorarak ve tartarak bulursun.',
    venus:
        'Venüs burada evindedir: romantik, ince, adil. Paylaşılan bir hayat sana yakışır.',
    mars:
        'Kavga etmez, ikna edersin. Yanında biri olunca daha kolay başlarsın.',
  ),
  'Akrep': (
    core:
        'Yarım yaşamazsın. Yüzeyin altını görür, güvendiğin az kişiye çok derin bağlanırsın.',
    gift: 'Derinlik. Herkesin kaçtığı konuda sen sakin kalırsın.',
    knot: 'Bırakmak. Unutmuş gibi yapar, bir yere not edersin.',
    energy: [
      'Akrep sessizlikte güç toplar. Bugün kapıyı kapat, kimseye hesap verme.',
      'Akrep dikkatin bugün ölçülü. Tek bir konuya in, sonunu gör.',
      'Akrep odağı çok güçlü. Zor, gizemli, kimsenin çözemediği iş bugün senin.',
    ],
    moon:
        'Çok hisseder, az gösterirsin. Güvendiğin birine anlatınca yükün yarıya iner.',
    rising: 'İnsanlar seni ilk gördüğünde gizemli, dikkatli ve güçlü bulur.',
    mercury: 'Söylenmeyeni duyarsın. Araştırmak ve sır tutmak doğal yeteneğin.',
    venus: 'Seversen tam seversin. Güven senin için çiçekten değerlidir.',
    mars: 'Sessizce kararlısın. Hedefini söylemez, varınca gösterirsin.',
  ),
  'Yay': (
    core:
        'Ufuk çizgisine bakarsın. Yeni yerler, yeni fikirler ve gülmek sana hava gibi gerekir.',
    gift: 'Umut. En sıkıcı günde bile bir macera bulursun.',
    knot:
        'Lafını tartmak. Doğruyu öyle bir söylersin ki sonradan "keşke" dersin.',
    energy: [
      'Yay yorulunca uzaklara dalar. Bugün yolculuğu bir belgesel ya da kitapla yap.',
      'Yay merakı bugün sakin. Yeni bir sokak, yeni bir tat güne yeter.',
      'Yay okunu gerdi. Plan yap, yola çık, yeni bir şey dene; ev bugün dar gelir.',
    ],
    moon:
        'Sıkışınca uzaklaşmak istersin. Açık hava ve kahkaha seni çabuk toparlar.',
    rising: 'İnsanlar seni ilk gördüğünde neşeli, açık ve rahat bulur.',
    mercury:
        'Büyük resmi görürsün, ayrıntı sonra gelir. Anlatırken biraz abartırsın, yakışır.',
    venus:
        'Aşkta özgürlük ve kahkaha ararsın. Birlikte keşfeden iki yol arkadaşı gibi.',
    mars:
        'Hedef uzaksa heyecanlanırsın. Yeter ki işin içinde yeni bir şey olsun.',
  ),
  'Oğlak': (
    core: 'Dağa bakıp yolu planlayan kişisin. Söz verdiysen yaparsın.',
    gift: 'Dayanıklılık. Zaman geçtikçe güzelleşen işler kurarsın.',
    knot: 'Dinlenmek. İş bitmeden durmayı kaytarmak sanırsın.',
    energy: [
      'Oğlak molayı da plana yazar. Bugün bir saatini hiçbir iş yapmadan geçir.',
      'Oğlak adımı bugün sakin ve düzgün. Bir basamak yeter, zirve kaçmıyor.',
      'Oğlak zirveye bakıyor. En önemli işi öne al, günün kalanı bonus.',
    ],
    moon:
        'Duygunu kontrol altında tutarsın. Yanında güçlü durmak zorunda olmadığın insanlar sana iyi gelir.',
    rising:
        'İnsanlar seni ilk gördüğünde ciddi, olgun ve güvenilir bulur. Şakan sonra çıkar.',
    mercury: 'Gerçekçi düşünür, az ve öz konuşursun. Söylediğin şey işe yarar.',
    venus:
        'Yavaş açılır, uzun seversin. Sevgini sözle değil, orada durarak gösterirsin.',
    mars: 'Disiplinin en büyük gücün. Herkes koşarken sen varırsın.',
  ),
  'Kova': (
    core:
        'Herkesin baktığı yere başka açıdan bakarsın. Kendin olmak senin için pazarlık konusu değil.',
    gift: 'Özgünlük. Başkasının aklına gelmeyen fikir sana sıradan gelir.',
    knot: 'Duygunu göstermek. Uzaktan bakınca soğuk sanılırsın, değilsin.',
    energy: [
      'Kova aklı uçarken bedeni unutur. Bugün telefonu bırak, pencereyi aç.',
      'Kova dengesi: biraz kalabalık, biraz yalnızlık. İkisine de yer ayır.',
      'Kova fikirleri akıyor. Kuralı tersine çevir, arkadaşlarını topla, dene.',
    ],
    moon:
        'Hissettiğine önce uzaktan bakarsın. Biraz alan bulunca kalbin kendiliğinden açılır.',
    rising:
        'İnsanlar seni ilk gördüğünde farklı, arkadaş canlısı ve biraz mesafeli bulur.',
    mercury:
        'Bağlantısız görünen şeyleri birleştirirsin. Buluşlar sana sıradan bir anda gelir.',
    venus: 'Önce arkadaş, sonra sevgili. Özgür bırakan sevgiye çok sadıksın.',
    mars:
        'Emirle değil, inandığın fikirle çalışırsın. Kendi yöntemini kurarsın.',
  ),
  'Balık': (
    core:
        'Dünyayı hissederek anlarsın. Hayal gücün, başkalarının görmediği bir kapı açar.',
    gift: 'Anlayış. Yanında herkes olduğu gibi olabilir.',
    knot: 'Sınır çizmek. Başkasının derdini alıp kendi cebine koyarsın.',
    energy: [
      'Balık yorulunca suya döner. Bugün uzun bir duş, sakin müzik, erken yatak.',
      'Balık bugün yüzeye yakın yüzüyor. Biraz hayal, biraz iş; ikisi de olur.',
      'Balık ilhamı kabardı. Çiz, yaz, söyle, dans et: hayalini bugün dışarı çıkar.',
    ],
    moon:
        'Çevrendeki havayı sünger gibi çekersin. Kendine ait sessiz bir saat seni yeniler.',
    rising: 'İnsanlar seni ilk gördüğünde yumuşak, hülyalı ve anlayışlı bulur.',
    mercury:
        'Kelimeyle değil, resimle düşünürsün. Sezgin çoğu zaman mantığından önce varır.',
    venus:
        'Severken sınır tanımazsın. Şiir, müzik, küçük mucizeler senin aşk dilin.',
    mars:
        'Akıntıyla gider, beklenmedik yerden varırsın. İlham gelince seni kimse tutamaz.',
  ),
};

const retroTexts = {
  Mover.mercury:
      'Merkür dünyadan bakınca geri gidiyormuş gibi görünür; aslında yönünü '
      'değiştirmez. Astrolojide bu günler eski mesajlara dönme, yeniden okuma '
      've yarım kalanı tamamlama zamanı sayılır.',
  Mover.venus:
      'Venüs dünyadan bakınca geri gidiyormuş gibi görünür; aslında yönünü '
      'değiştirmez. Astrolojide bu günler zevkine ve sevdiklerine yeniden '
      'bakma, eski bir şarkıya dönme zamanı sayılır.',
  Mover.mars:
      'Mars dünyadan bakınca geri gidiyormuş gibi görünür; aslında yönünü '
      'değiştirmez. Astrolojide bu günler tempoyu ayarlama, başladığın bir '
      'işi elden geçirme zamanı sayılır.',
};

const signArt = {
  'Koç': 'aries',
  'Boğa': 'taurus',
  'İkizler': 'gemini',
  'Yengeç': 'cancer',
  'Aslan': 'leo',
  'Başak': 'virgo',
  'Terazi': 'libra',
  'Akrep': 'scorpio',
  'Yay': 'sagittarius',
  'Oğlak': 'capricorn',
  'Kova': 'aquarius',
  'Balık': 'pisces',
};

const signPlaces = {
  'Koç': 'Koç\'ta',
  'Boğa': 'Boğa\'da',
  'İkizler': 'İkizler\'de',
  'Yengeç': 'Yengeç\'te',
  'Aslan': 'Aslan\'da',
  'Başak': 'Başak\'ta',
  'Terazi': 'Terazi\'de',
  'Akrep': 'Akrep\'te',
  'Yay': 'Yay\'da',
  'Oğlak': 'Oğlak\'ta',
  'Kova': 'Kova\'da',
  'Balık': 'Balık\'ta',
};
