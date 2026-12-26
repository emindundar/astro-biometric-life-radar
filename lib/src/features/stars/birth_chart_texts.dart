import '../time/touch.dart';
import '../two/two.dart';
import 'birth_chart.dart';

const planetTopics = {
  Planet.sun: 'kendin olma hâlin',
  Planet.moon: 'neyle rahatladığın',
  Planet.mercury: 'nasıl düşündüğün',
  Planet.venus: 'nasıl sevdiğin',
  Planet.mars: 'nasıl harekete geçtiğin',
  Planet.jupiter: 'nerede büyüdüğün',
  Planet.saturn: 'neye emek verdiğin',
  Planet.uranus: 'nerede farklı olduğun',
  Planet.neptune: 'neyi hayal ettiğin',
  Planet.pluto: 'neyi baştan kurduğun',
  Planet.rising: 'nasıl göründüğün',
};

const houseTopics = [
  'kendin ve ilk izlenimin',
  'sahip oldukların ve değer verdiklerin',
  'konuşma, yakın çevre ve kısa yollar',
  'ev, aile ve köklerin',
  'oyun, aşk ve yaratıcılık',
  'günlük düzen ve küçük işler',
  'ikili ilişkiler ve ortaklık',
  'paylaşılanlar ve derin konular',
  'uzak yollar, öğrenme ve inandıkların',
  'iş, hedef ve herkesin gördüğü yanın',
  'arkadaşlar, topluluk ve umutların',
  'yalnızlık, dinlenme ve iç dünyan',
];

const jupiterSigns = [
  'Cesaret ettikçe açılırsın. Şansı beklemez, ilk adımı atıp yolda bulursun.',
  'Yavaş yavaş biriktirdikçe büyürsün. Keyif aldığın şeyde bolluk hissedersin.',
  'Merak ettikçe genişlersin. Yeni bir konu, yeni bir insan sana kapı olur.',
  'Yakınlarına kucak açtıkça büyürsün. Evinde herkese yer vardır.',
  'Kendini gösterdikçe açılırsın. Cömertliğin de neşen de kalabalığı ısıtır.',
  'İşini iyi yaptıkça büyürsün. Küçük ayrıntıda büyük fırsat görürsün.',
  'Başkasıyla birlikte büyürsün. Adil bir ortaklık seni olduğundan ileri taşır.',
  'Derine indikçe güçlenirsin. Yüzeyde kalan hiçbir şey seni doyurmaz.',
  'Yolda oldukça büyürsün. Uzak bir yer ya da büyük bir fikir gözünü parlatır.',
  'Sabırla tırmandıkça büyürsün. Hayalini takvime yazdığında ciddileşir.',
  'Kalabalığın aklına güvendikçe açılırsın. Sıra dışı fikirlere yer açarsın.',
  'Sezgine kulak verdikçe genişlersin. İyiliğin ölçüsünü tutmazsın.',
];

const saturnSigns = [
  'Sabretmeyi öğrenirsin. Hızını yöneterek attığın adım en sağlam adımın olur.',
  'Güveni kendi elinle kurarsın. Az ama sağlam olan sana iyi gelir.',
  'Sözünü tartarsın. Bir konuyu gerçekten öğrenmeden konuşmak istemezsin.',
  'Duygunu göstermek zaman ister. Güvendiğinde en sağlam yuvayı sen kurarsın.',
  'Kendini göstermeye çekinebilirsin. Emek verdiğin işle görünmek sana yakışır.',
  'Kusursuzu ararsın. "Yeterince iyi" demeyi öğrenmek seni hafifletir.',
  'Adaleti ciddiye alırsın. Verdiğin söz de kurduğun ilişki de uzun ömürlüdür.',
  'Kolay açılmazsın. Güvenini kazanan kişinin sonuna kadar yanında olursun.',
  'İnandığın şeyi sınarsın. Hazır cevaplar yerine kendi doğrunu kurarsın.',
  'Sorumluluk sana doğal gelir. Kendine mola vermeyi de işten saymalısın.',
  'Kendi kurallarını koyarsın. Fikrin ancak işe yarıyorsa değerlidir.',
  'Hayaline sınır çizmeyi öğrenirsin. Sezgini düzenle birleştirince parlarsın.',
];

const sharedSigns =
    'burcunu yaşıtlarınla paylaşırsın: orada yıllarca kalır. Sana özgü olan';

const houseTexts = {
  Planet.sun: [
    'Girdiğin yerde fark edilirsin. Kendin olmak için izin beklemezsin.',
    'Değerini kendi emeğinde görürsün. Elinle kurduğun şey sana güven verir.',
    'Konuşurken, yazarken, öğrenirken en çok kendin olursun.',
    'Merkezin evin. Köklerini bildikçe daha rahat parlarsın.',
    'Oynarken ve üretirken ışıldarsın. Yaptığın şeye imzanı atarsın.',
    'İşe yaramak seni mutlu eder. İyi kurulmuş bir gün en güzel sahnendir.',
    'Birinin karşısında kendini daha net görürsün. İkili işler sana göre.',
    'Derin sohbette açılırsın. Herkesin sustuğu konuyu merak edersin.',
    'Ufkun genişledikçe kendin olursun. Yol, kitap, fikir: üçü de senin.',
    'Bir hedefe yürürken parlarsın. Yaptığın işin görünmesi sana iyi gelir.',
    'Topluluğun içinde kendini bulursun. Ortak bir hayal seni canlandırır.',
    'En çok yalnızken dolarsın. Sahnenin arkası da senin için sahnedir.',
  ],
  Planet.moon: [
    'Duygun yüzünden okunur. Saklamaya çalışsan da yakınların anlar.',
    'Tanıdık eşyalar ve sevdiğin tatlar seni sakinleştirir.',
    'Anlattıkça rahatlarsın. Bir telefon konuşması gününü değiştirir.',
    'Evin sığınağın. Kendi köşen olmadan dinlenmiş sayılmazsın.',
    'Neşelenmek için oynarsın. Çocuksu yanın en sıcak yanın.',
    'Düzen seni yatıştırır. Küçük bir işi bitirmek duygunu toparlar.',
    'Yanında biri olunca rahatlarsın. Karşındakinin hâlini hemen sezersin.',
    'Duyguların derinden akar. Az kişiye açılır, onlara tam açılırsın.',
    'Uzaklara bakmak seni ferahlatır. Yeni bir yer ruhuna iyi gelir.',
    'Duygunu işine katarsın. Seni tanımayanlar bile sıcaklığını fark eder.',
    'Arkadaşların ikinci ailen. Bir gruba ait olmak içini rahatlatır.',
    'Duygunu önce kendine anlatırsın. Sessiz bir saat seni onarır.',
  ],
  Planet.mercury: [
    'Aklından geçeni çabuk söylersin. Seni ilk önce sözünle tanırlar.',
    'Neyin neye değdiğini iyi tartarsın. Karar vermeden önce sayarsın.',
    'Kelimeler evinde. Sorar, anlatır, bağlantı kurarsın.',
    'En iyi evde düşünürsün. Aile hikâyeleri aklında yer tutar.',
    'Fikirlerle oynarsın. Anlattığın hikâyeye biraz da oyun katarsın.',
    'Liste yapmayı seversin. Karışık bir işi adımlara bölersin.',
    'Karşılıklı konuşarak düşünürsün. İyi bir soru aklını açar.',
    'Satır aralarını okursun. Söylenmeyeni de duyarsın.',
    'Büyük resmi düşünürsün. Yeni bir dil, yeni bir fikir seni heyecanlandırır.',
    'Sözün iş yerinde ağırlık taşır. Anlatmak senin mesleğinin parçası.',
    'Fikirlerin kalabalıkta büyür. Birlikte düşünmeyi seversin.',
    'Aklın sessizlikte çalışır. En iyi fikirler sana kendi başınayken gelir.',
  ],
  Planet.venus: [
    'Sevimliliğin kapıdan önce girer. Görünüşüne küçük bir özen katarsın.',
    'Güzel ve sağlam olanı seçersin. Sevdiğin şeyi uzun yıllar saklarsın.',
    'Tatlı dilin var. Sevgini mesajla, sözle, küçük bir notla gösterirsin.',
    'Güzelliği evinde ararsın. Kurduğun sofra sevgini anlatır.',
    'Aşkı oyun gibi yaşarsın. Flört, müzik ve renk hayatından eksik olmaz.',
    'Sevgini yardım ederek gösterirsin. Günlük işlere zarafet katarsın.',
    'Birlikte olmak sana yakışır. Karşındakine kendini özel hissettirirsin.',
    'Yarım sevemezsin. Yakınlığın derin ve sadıktır.',
    'Uzak yerlere, farklı insanlara kolay gönül verirsin.',
    'İnsanlarla çalışırken kolay sevilirsin. Zevkin işine de yansır.',
    'Dostluk sevginin temeli. Önce arkadaş, sonrası kendiliğinden.',
    'Sevgini sessizce taşırsın. Bazen söylemeyi unutur, içinden seversin.',
  ],
  Planet.mars: [
    'Beklemeden başlarsın. Enerjin odaya senden önce girer.',
    'Sahip olduğunu emekle kazanır, gerekince korursun.',
    'Sözün hızlı ve keskindir. Tartışmayı oyun gibi seversin.',
    'Gücünü evine harcarsın. Taşımak, kurmak, onarmak sana göre.',
    'Yarışmayı seversin. Bir şey yaratırken durdurulamazsın.',
    'Çalışırken yerinde duramazsın. İş bitmeden oturmak sana zor gelir.',
    'Karşında biri olunca hızlanırsın. İyi bir rakip seni geliştirir.',
    'Zor konudan kaçmazsın. Gücün sessiz ama derindir.',
    'İnandığın şey için yola çıkarsın. Uzak hedef seni ateşler.',
    'Hedefe kilitlenirsin. İşinde ilk adımı atan sen olursun.',
    'Kalabalığı harekete geçirirsin. Birlikte yapılan işte öne çıkarsın.',
    'Gücünü göstermeden kullanırsın. Perde arkasında çok iş başarırsın.',
  ],
  Planet.jupiter: [
    'İyimserliğin yüzünde. İnsanlar yanında rahatlar.',
    'Paylaştıkça elindekinin değeri büyür.',
    'Öğrendikçe açılırsın. Anlattıkların başkasına da ufuk olur.',
    'Kapın herkese açık. Geniş sofralar sana iyi gelir.',
    'Neşen bulaşıcı. Yaratıcı bir uğraş seni büyütür.',
    'Yardım ettikçe gelişirsin. Günlük işlerde bile bir anlam bulursun.',
    'Doğru insanlarla büyürsün. Ortaklıklar sana kapı açar.',
    'Güven ortamında zenginleşirsin. Paylaşılan sır seni güçlendirir.',
    'Dünya senin okulun. Yolculuk da kitap da seni aynı yere taşır.',
    'Hedefin büyük, bakışın geniş. İşinde insanlara ilham verirsin.',
    'Çevren geniş, hayalin ortak. Dostların sana yol gösterir.',
    'İç dünyan bereketli. Sessizlikte bulduğun şey sana yeter.',
  ],
  Planet.saturn: [
    'İlk bakışta ciddi durursun. Tanıdıkça insanlar sıcaklığını görür.',
    'Güvenini adım adım kurarsın. Aceleyle alınan şey sana göre değil.',
    'Az konuşur, öz konuşursun. Sözünün arkasında durursun.',
    'Ailende sorumluluk alırsın. Kendi yuvanı sağlam temele kurarsın.',
    'Eğlenmeyi ciddiye alırsın. Kendine oynama izni vermek iyi gelir.',
    'Düzeni sen kurarsın. Emeğin küçük ama hiç aksamaz.',
    'Söz vermeden önce tartarsın. Verdiğin söz uzun sürer.',
    'Derin konulara temkinle yaklaşırsın. Güvenin zamanla açılır.',
    'Bilgiyi sınayarak öğrenirsin. İnandığın şeyin altını doldurursun.',
    'Zirveye merdivenle çıkarsın. Yıllar emeğini görünür kılar.',
    'Az ama eski dostlukları seversin. Topluluğun yükünü sen de taşırsın.',
    'Yalnızlığı iyi kullanırsın. Kimse görmese de çalışırsın.',
  ],
  Planet.uranus: [
    'Kimseye benzemezsin. Tarzın bir günde değişebilir.',
    'Değer anlayışın kendine özgü. Herkesin istediğini değil, içine sineni istersin.',
    'Aklın şimşek gibi çakar. Herkesin sorusuna başka yerden bakarsın.',
    'Evin alışılmadık. Kökün olsun istersin ama özgür kalarak.',
    'Yaratıcılığın sürprizli. Kuralı bozduğunda en güzel işin çıkar.',
    'Aynı düzen seni sıkar. İşini kendi yönteminle yaparsın.',
    'İlişkide nefes alacak yer istersin. Farklı insanlar seni çeker.',
    'Eski olanı bırakmaktan korkmazsın. Değişim seni tazeler.',
    'İnançların kendi yolunu bulur. Beklenmedik yolculukları seversin.',
    'İşine kendi yöntemini katarsın. Alışılmışı denemeden kabul etmezsin.',
    'Arkadaşların birbirine benzemez. Yarının fikirlerini erken duyarsın.',
    'Sezgin ansızın gelir. İçinde kimsenin bilmediği bir mucit yaşar.',
  ],
  Planet.neptune: [
    'Bulunduğun yerin havasını üstüne alırsın. Seni herkes başka görür.',
    'Eşyanın değil hatırasının peşindesin. Bir şarkı bile sana hazine olur.',
    'Anlatırken resim çizersin. Aklın kolayca hayale dalar.',
    'Evin bir düş gibi. Eski fotoğraflar seni derinden etkiler.',
    'Hayal gücün taşar. Müzik, resim, masal: birinde kendini bulursun.',
    'İşine şefkat katarsın. Gününü küçük notlarla toplamak iyi gelir.',
    'Karşındakinin en güzel hâlini görürsün. Arada gerçeğine de bak.',
    'Görünmeyeni sezersin. Rüyaların sana ilham verir.',
    'Anlam arayışın hiç bitmez. Uzaklar sana masal gibi gelir.',
    'İşinde ilham ararsın. Yaptığın şeyin birine dokunmasını istersin.',
    'İdealist dostlukların var. Ortak bir düş seni bir araya getirir.',
    'İç dünyan deniz gibi. Dinlenmek için suya, müziğe, sessizliğe gidersin.',
  ],
  Planet.pluto: [
    'Bakışın güçlü. Hayatında birkaç kez kendini baştan kurarsın.',
    'Neye değer verdiğini kökten sorgularsın. Az şeye sıkı bağlanırsın.',
    'Sorunun dibine inersin. Sözün insanda iz bırakır.',
    'Köklerini kazar, kendi hikâyeni yeniden yazarsın.',
    'Yaratırken bütününü ortaya koyarsın. Yarım heves sana göre değil.',
    'Bir işi baştan sona yeniler, düzeni kökünden değiştirirsin.',
    'İlişkilerin seni dönüştürür. Yüzeysel bağ sana yetmez.',
    'Derinlik senin evin. Zor konuşmaların ustasısın.',
    'İnandığını baştan kurarsın. Büyük sorular seni hiç bırakmaz.',
    'Hedefin güçlü. İşinde bir şeyi kökten değiştirmek istersin.',
    'Topluluklarda dengeyi değiştirirsin. Az ama yoğun dostlukların var.',
    'Gücün görünmez. İçinde sürekli bir şeyleri yeniler, tazelersin.',
  ],
};

const linkTexts = {
  'sun/moon': [
    'İsteğinle duygun aynı yöne bakar. Kendinle kolay anlaşırsın.',
    'İstediğin şeyle seni rahatlatan şey farklı. İkisine de sıra vermek seni dengeler.',
  ],
  'sun/mercury': [
    'Düşündüğün gibi yaşarsın. Sözün de kendin gibidir.',
    'Düşündüğün gibi yaşarsın. Sözün de kendin gibidir.',
  ],
  'sun/venus': [
    'Sevimliliğin doğal. Güzel olana kendiliğinden yönelirsin.',
    'Sevimliliğin doğal. Güzel olana kendiliğinden yönelirsin.',
  ],
  'sun/mars': [
    'İstedin mi yaparsın. Kararınla hareketin arasında mesafe yok.',
    'Enerjin çok, sabrın az. Hareket etmek seni yumuşatır.',
  ],
  'moon/mercury': [
    'Duygunu kolayca söze dökersin. İyi bir dinleyicisin.',
    'Aklın başka, gönlün başka konuşabilir. Yazmak ikisini buluşturur.',
  ],
  'moon/venus': [
    'Sıcak ve naziksin. Yanında insanlar kendini evinde hisseder.',
    'Sevgi isterken mesafe de istersin. Ne istediğini söylemek işini kolaylaştırır.',
  ],
  'moon/mars': [
    'Duygun seni harekete geçirir. İçinden geleni çabuk yaparsın.',
    'Çabuk parlarsın, çabuk geçer. Üç nefes araya girince sözün yumuşar.',
  ],
  'mercury/venus': [
    'Tatlı konuşursun. Zevkli cümleler kurar, kolay gönül alırsın.',
    'Tatlı konuşursun. Zevkli cümleler kurar, kolay gönül alırsın.',
  ],
  'mercury/mars': [
    'Aklın hızlı, sözün net. Karar vermen uzun sürmez.',
    'Sözün düşüncenden hızlı çıkabilir. Göndermeden bir daha oku.',
  ],
  'venus/mars': [
    'Çekiciliğin enerjinden gelir. Sevdiğin şeyin peşinden gidersin.',
    'Bir yanın yaklaşır, bir yanın kaçar. Bu gerilim seni canlı tutar.',
  ],
  'sun/jupiter': [
    'İyimserliğin güçlü. Kendine de başkasına da alan açarsın.',
    'Çok şeye birden evet dersin. Azını seçtiğinde daha çok parlarsın.',
  ],
  'sun/saturn': [
    'Sabrın gücün. Sorumluluk aldığında sana güvenilir.',
    'Kendine sert davranabilirsin. Yaptığını görmek de işin parçası.',
  ],
  'sun/uranus': [
    'Kendin olmaktan çekinmezsin. Farklılığın seni ileri taşır.',
    'Kural sana dar gelir. Özgürlüğünle sözünü dengelemeyi öğrenirsin.',
  ],
  'sun/neptune': [
    'Hayal gücün kimliğinin parçası. İnsanlara ilham verirsin.',
    'Kendini başkalarının gözünden görebilirsin. Kendi sesini ara ara dinle.',
  ],
  'sun/pluto': [
    'İraden derin. Kendini yenilemeyi bilirsin.',
    'Kontrolü bırakmak sana zor gelir. Güvendikçe hafiflersin.',
  ],
  'moon/jupiter': [
    'Gönlün geniş. İyimserliğin etrafına da iyi gelir.',
    'Duyguların büyür, taşar. Biraz ölçü sana yer açar.',
  ],
  'moon/saturn': [
    'Duygunu sakince taşırsın. Zor günde sırtını yaslayacakları kişisin.',
    'Duygunu içinde tutabilirsin. Güvendiğin birine anlatmak yükünü azaltır.',
  ],
  'moon/uranus': [
    'Sezgin ani ve isabetli. Duygularını özgürce yaşarsın.',
    'Keyfin bir anda değişebilir. Sana ait bir köşe seni sakinleştirir.',
  ],
  'moon/neptune': [
    'Başkasının hissini hemen alırsın. Müzik sana çok şey anlatır.',
    'Başkasının duygusunu kendininki sanabilirsin. Kısa bir yalnızlık ayırmana yardım eder.',
  ],
  'moon/pluto': [
    'Derin hisseder, derin bağlanırsın. Gizli kalanı sezersin.',
    'Duyguların yoğun gelir. Söze dökünce hafifler.',
  ],
  'mercury/jupiter': [
    'Büyük düşünür, iyi anlatırsın. Öğrenmek sana keyif verir.',
    'Çok söz verebilirsin. Ayrıntıyı da yazmak işini kolaylaştırır.',
  ],
  'mercury/saturn': [
    'Düşüncen düzenli. Zor konuyu sabırla çözersin.',
    'Söylemeden önce çok tartarsın. İlk cümleyi kurmak yolu açar.',
  ],
  'mercury/uranus': [
    'Aklın yenilikçi. Beklenmedik çözümler bulursun.',
    'Aklın hızla atlar. Fikrini not almak onu yakalar.',
  ],
  'mercury/neptune': [
    'Şiirli düşünürsün. Sezginle aklın birlikte çalışır.',
    'Hayalle bilgi karışabilir. Önemli şeyi iki kez okumak iyi gelir.',
  ],
  'mercury/pluto': [
    'Bir konunun köküne inersin. Araştırmak sana göre.',
    'Bir konuyu kolay bırakmazsın. Ara vermek yeni bir yol gösterir.',
  ],
  'venus/jupiter': [
    'Sevgin cömert. Güzel anları çoğaltmayı bilirsin.',
    'Keyifte ölçüyü kaçırabilirsin. Az ve güzel olan sana daha iyi gelir.',
  ],
  'venus/saturn': [
    'Sevgin ağırbaşlı ve uzun ömürlü. Söz verdiğinde tutarsın.',
    'Sevildiğine inanmak zaman alabilir. Küçük bir iltifatı kabul etmekle başla.',
  ],
  'venus/uranus': [
    'Farklı olana gönül verirsin. İlişkide tazeliği seversin.',
    'Yakınlık da istersin, özgürlük de. İkisini söylemek işi kolaylaştırır.',
  ],
  'venus/neptune': [
    'Sevgin romantik, zevkin ince. Sanat ruhuna yakın.',
    'Kişiyi değil hayalini sevebilirsin. Gerçeğini tanımak da güzeldir.',
  ],
  'venus/pluto': [
    'Tutkuyla seversin. Bağların seni değiştirir.',
    'Sevgide ya hep ya hiç diyebilirsin. Orta yol da sevgidir.',
  ],
  'mars/jupiter': [
    'Cesaretin iyimserliğinle birleşir. Büyük işe rahatça girersin.',
    'Gücünü fazla dağıtabilirsin. Tek hedef seçmek seni hızlandırır.',
  ],
  'mars/saturn': [
    'Gücünü ölçülü kullanırsın. Uzun yolda yorulmazsın.',
    'Bir ayağın gazda, bir ayağın frende. Küçük adımlar bu düğümü çözer.',
  ],
  'mars/uranus': [
    'Hızlı ve özgün davranırsın. Yeni yöntemler denersin.',
    'Birden harekete geçebilirsin. Bir nefes beklemek yönünü netleştirir.',
  ],
  'mars/neptune': [
    'İlhamla hareket edersin. İnandığın iş seni yormaz.',
    'Hevesin bazen sise karışır. Adımı küçültmek yolu gösterir.',
  ],
  'mars/pluto': [
    'İraden sarsılmaz. Bitti denen yerden yeniden başlarsın.',
    'Gücün yoğun birikir. Bedenini hareket ettirmek onu akıtır.',
  ],
  'sun/rising': [
    'Göründüğün gibisin. İçinle dışın birbirini tamamlar.',
    'Seni ilk gören başka, tanıyan başka anlatır. İkisi de sensin.',
  ],
  'moon/rising': [
    'Sıcaklığın hemen hissedilir. Duygunu saklamazsın.',
    'Göstermek istediğinle hissettiğin farklı olabilir. Yakınların bunu bilir.',
  ],
  'mercury/rising': [
    'Kendini iyi anlatırsın. Merakın yüzünden okunur.',
    'Söylediğin başka anlaşılabilir. Bir örnek vermek işe yarar.',
  ],
  'venus/rising': [
    'Zarafetin ilk bakışta görünür. İnsanlar sana kolay ısınır.',
    'Beğenilmek istersin. Kendi beğendiğin hâlin en güzeli.',
  ],
  'mars/rising': [
    'Enerjin belli olur. Girdiğin yere hareket getirirsin.',
    'İlk izlenimin sert olabilir. Bir gülümseme havayı yumuşatır.',
  ],
  'jupiter/rising': [
    'Neşen ve iyimserliğin hemen fark edilir.',
    'Kendini olduğundan büyük ya da küçük gösterebilirsin. Olduğun kadarı yeter.',
  ],
  'saturn/rising': [
    'Güven verirsin. Yaşına göre olgun durursun.',
    'Mesafeli görünebilirsin. Tanıdıkça sıcaklığın çıkar.',
  ],
  'uranus/rising': [
    'Tarzın kendine özgü. Kalabalıkta seçilirsin.',
    'İnsanları şaşırtırsın. Bunu biraz da seversin.',
  ],
  'neptune/rising': [
    'Yumuşak ve gizemli bir hâlin var.',
    'Herkes sende başka bir şey görür. Kendini anlatmak iyi gelir.',
  ],
  'pluto/rising': [
    'Bakışın etkili. Az konuşsan da varlığın hissedilir.',
    'Yoğunluğun ilk anda hissedilir. Biraz açılmak karşındakini rahatlatır.',
  ],
};

const _hard = {Planet.mars, Planet.saturn};

String linkText(Link link) {
  final texts = linkTexts['${link.a.name}/${link.b.name}'];
  if (texts == null) {
    return 'Bu açı aylarca, bazen yıllarca sürer: yaşıtlarının çoğunda da var.';
  }
  final isTense = switch (link.angle) {
    0 => _hard.contains(link.a) || _hard.contains(link.b),
    90 || 180 => true,
    _ => false,
  };
  return texts[isTense ? 1 : 0];
}

const bornBack =
    'Doğduğunda geri gidiyor gibi görünüyordu. Astrolojide bu, onu önce '
    'içinden yaşadığını anlatır.';

const elementNames = {
  Element.fire: 'Ateş',
  Element.earth: 'Toprak',
  Element.air: 'Hava',
  Element.water: 'Su',
};

const elementTexts = {
  Element.fire:
      'Haritanda en çok ateş var: hevesle başlar, bulunduğun yeri ısıtırsın.',
  Element.earth:
      'Haritanda en çok toprak var: elle tutulan işi sever, sözünde durursun.',
  Element.air:
      'Haritanda en çok hava var: konuşarak, okuyarak, merak ederek yaşarsın.',
  Element.water:
      'Haritanda en çok su var: önce hisseder, sonra düşünürsün. Sezgin güçlü.',
};
