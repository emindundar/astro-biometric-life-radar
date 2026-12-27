# Astro: ürün tasarımı

## Ne ve kimin için
Doğum haritana göre her gün değişen burç yorumu ve 20 saniyelik günlük kart. İnsanlar burçları
sevdikleri için indirir; Pilo, oyunlar ve cep bunun tadıdır. İstenenler ve durumları: `docs/istekler.md`. İlk hedef: Türkiye'de
25-40 yaş, çalışan, çoğu kadın kullanıcı. Amaç: abonelikle gelir.

**Ana kural: beden karar verir, gökyüzü anlatır.** Enerji başlığı ve öğüdü seçer;
Ay'ın kullanıcının haritasında bulunduğu ev konuyu seçer.

**Asıl hedef: keyif.** Bu bir ihtiyaç uygulaması değil; insan canı istediği için
açar, sevdiği için öder. Kolaylık, işe yararlık ve güzellik özellik sayısından önce
gelir. Her ekran bir oyun gibi düşünülür: Pilo canlıdır, dokunulan şey karşılık
verir, animasyon ustaca ve kısadır. Yeni iş şu soruyu geçmeli: "Bunu görünce
gülümser mi, yarın yine açar mı?"

## Kararlar
| Konu | Karar | Neden | Elenen yollar |
|---|---|---|---|
| Metin | Önceden yazılmış, incelenmiş | Hukuki risk, hız, maliyet | Her kartı yapay zekânın yazması; sohbet botu |
| Hesaplama | Telefonda, `astro_ephemeris` (MIT) | Sunucu yok, internetsiz çalışır | Sunucuda Swiss Ephemeris (AGPL ya da ücretli lisans) |
| Kayıt | Telefonda. İsteyenin kopyası kendi bulutunda: iki platformda Google Drive'ın gizli uygulama klasörü, iPhone'da sonra iCloud | Telefon değişince her şey gelir, veri bize hiç uğramaz, büyüdükçe fatura gelmez | Firebase ve Supabase: doğum bilgisini biz saklarız, KVKK yükü ve kullanıcı arttıkça ücret. Kendi sunucumuz: bakımı ve güvenliği bizde. Üye kaydı ve şifre: sızma riski |
| İnternet | Herkese aynı içerik iner. Kullanıcı bilgisi yalnızca kendisi isterse kendi Google Drive'ına gider, bize gelmez | Uygulama internetsiz de çalışır | Her şeyi sunucuya bağlamak |
| Yapay zekâ | Hazırlıkta: taslak yazar, kurallara göre denetlenir, sonra pakete girer | Kötü girdi ona ulaşamaz, yanlış söz kullanıcıya gitmez, kart başına ücret yok | Sohbet botu; kullanıcının yazdığını yapay zekâya göndermek |
| Yaş | 16+; Apple Health bağlantısı 18+ | İçerik gençlere uygun, veri telefondan çıkmıyor. Sağlık verisinde yetişkin onayı aranır | 18+ (gereksiz daraltır), 13+ (veli onayı yükü) |
| Platform | iPhone ve Android birlikte | Türkiye'de Android çok yaygın; kullanıcı ikisini de istedi | Önce yalnızca iPhone |
| Gelir | Abonelik | Sağlık verisi reklamda kullanılamaz | Reklam, jeton |

`astro_ephemeris` yeni ve az kullanılan bir paket. Bu yüzden sürümü sabittir ve
Swiss Ephemeris ile üretilmiş 120 haritaya karşı test edilir.

`astro_backend` ilk sürümde kullanılmaz. Eşitleme gibi sunucu isteyen bir özellik
gelirse geri döneriz.

## Görünüm ve akış
**Pilo**, küçük bir ay, uygulamanın yüzüdür. Belindeki çember enerjisini gösterir:
yorgunken yere düşer, enerjikken hızla döner. Dokununca sevinir, öğüdü kartla uzatır.

- **Dört bölüm:** altta sabit bir çubuk vardır. *Bugün* günlük kart ve özettir. *Burcum* yorumu, haritayı, zaman çarkını ve
  İkiniz'i taşır; çubukta kişinin kendi burç oyuncağı durur. *Gökyüzü* şehrin üstündeki gerçek gökyüzünü çizer;
  gökyüzüne tut, takvim, mektup ve anı onun altındadır. *Günlüğüm* işleri ve günleri tutar. Dişli düğmesi
  yalnızca ayarları açar. Kart çevrilirken ve ilk kartta çubuk görünmez. Yeni özellik ana ekrana kart olarak
  eklenmez, bir bölümün içine girer. Nedeni: `docs/tasarim-elestirisi.md`.
- **Tek ekran, tek iş.** Üstte ilerleme, ortada sahne, altta tek kırmızı buton.
  Beyaz buton ikinci seçenektir; öğüt sorusunda iki cevap da
  beyazdır, çünkü yönlendirme cevabı bozar. Buton ne yapacağını yazar.
- **Günlük akış:** seç → tempo → günün konusu → öğüt → özet. Özette günün
  yorumunun başı, öğüt ve hafta durur, cepte uygun bir iş varsa adı söylenir; uygulama "yarın görüşürüz" der ve yarın gökyüzünde kişinin haritasına neyin dokunacağını söyler, anlamını sabaha bırakır (ne olacağını söylemez); bir saat sonra yeniden açılırsa saate göre selam verir.
- **Varsayılan değer cevap sayılmaz:** tarih ve saat seçilmeden devam edilemez.
- **Dokunulan şey tepki verir.** Enerji, Pilo'nun çemberindeki boncuk kaydırılarak
  seçilir; günün kartı sapan gibi çekilip bırakılır; cevap verilince haftaya damga
  iner. Hepsi düz dokunuşla, VoiceOver ile ve "Hareketi azalt" açıkken de çalışır.
- **Pilo'nun cebi:** kullanıcı aklındaki gerçek işi kendi kelimeleriyle yazar, "Hafif",
  "Orta" ya da "Ağır"a dokununca iş cebe uçar. Kart cevaplanınca Pilo o günün enerjisine
  uyan tek işi çıkarır: en ağır olandan, eşitse en eskiden başlar. Yorgun güne ağır iş
  verilmez; bekleyen iş için suçlama, süre ve sayaç yoktur. Biten işe damga iner, ay
  özetinde görünür. Uygulama yazıyı yorumlamaz.
  **Günün yükü:** biten işler puan olur (hafif 1, orta 2, ağır 3) ve çemberde toplanır;
  cepte olmayan iş "Bugün yaptığımı yaz" ile eklenir. Aynı iş yorgun günde daha ağır sayılır.
  Pilo yüke göre küçük bir öneri söyler, konusunu Ay'ın o günkü evi seçer. Puan başarı
  notu değildir: dünle karşılaştırılmaz, iş yoksa hiç görünmez. Cep ana ekran aracına gitmez: kilit
  ekranında başkası okuyabilir.
- **Ses ve titreşim:** Pilo dokununca oyuncak gibi ses verir; üst üste dört dokunuşta gıdıklanıp güler. Boncuk
  kaydıkça tık tık titrer, bırakınca Pilo o enerjinin sesini çıkarır: "Düşük"te esner gibi iner, "Yüksek"te sevinçle
  tırmanır. Sapan gerildikçe titrer, damga "tok" iner, iş cebe "hop" düşer, gökyüzüne inen yıldız çınlar, uyutma
  sallanışları bir ninni çalar. Kurallar: ses yalnızca kullanıcının yaptığına cevaptır, uygulama açılınca kendiliğinden ses
  çıkmaz; gökyüzüne tutulan telefon aranan ışığı bulunca bir kez çınlar; kısa ve kısıktır; telefon sessizdeyse susar, çalan müziği kesmez; "Ayarlar"dan kapanır. Düz butonlar ses
  çıkarmaz, yoksa tatlı olan sıradanlaşır. Pilo kullanıcı yüzünden üzülmez: "Bana göre değil" denince merakla "hmm?"
  der, gelinmeyen gün için hiç üzülmez. Sesler `tool/art/sounds.py` ile üretilir, dışarıdan alınmaz.
- **Pilo'nun tepkileri:** üstünde parmak gezdirilince gözlerini kısar ve mırlar; telefon sallanınca başı döner, tepesinde
  yıldızlar döner; yarım dakika dokunulmayınca sessizce esner. Esnemek sitem değildir: söz söylemez, ses çıkarmaz, enerjik
  günde ve "Hareketi azalt" açıkken hiç olmaz. Pilo zıplayan, kart uzatan ya da uyuyan hâlindeyken esnemez.
- **Burç yorumu:** uygulamanın kalbidir. Telefon, o gün gökyüzünde gerçekten duran gezegenlerin kişinin doğduğu
  andaki gezegenleriyle yaptığı açıları hesaplar ve en belirginini anlatır; aynı burçtan iki kişi aynı yorumu
  görmez. Hangi gezegenin neyle açı yaptığı her zaman yazar. Altında Ay'ın burcu, "aşk", "iş" ve "enerji" için
  gezegenlerin haritada durduğu evler ve Ay'ın evine göre her gün değişen bir söz, burcun karakterine ve seçilen enerjiye göre bir söz vardır. Merkür,
  Venüs ve Mars retrosu gerçek tarihleriyle söylenir. Doğum saati yoksa Ay ve yükselen kullanılmaz. Gelecek söylenmez:
  "bugün şu öne çıkıyor" denir, "şu olacak" denmez. Kartı cevaplamadan da okunur; bildirim onun başlığını söyler.
- **Önündeki yedi gün:** yorumun altında, yarından başlayan yedi oyuncak durur: o gün haritaya en belirgin dokunan gezegen, o Ay ise Ay'ın
  burcu. Dokununca o günün gerçek açısı, Ay'ın evi ve planlamaya yarayan küçük bir öneri yazar; yeni ay ve dolunay da söylenir. En seyrek dokunuşun
  günü yıldızlıdır, bu iyi ya da kötü demek değildir. Günün asıl sözü o sabaha kalır. Ücretsizdir.
- **Önündeki otuz gün:** yedi günün altından açılır. Ayın konusunu Güneş'in haritada en uzun durduğu ev verir. Takvimde öne çıkan günler
  oyuncağıyla durur: yavaş gezegenlerin, Mars'ın ve Güneş'in dokunuşları (en çok beş), yeni ay, dolunay, retronun başı ve sonu. Her güne dokunulur; sözü yedi
  günle ve Ay takvimiyle aynıdır. Altında aşk, iş ve enerjinin gezegenleri ve hangi gün ev değiştirdikleri yazar. İyi ya da kötü gün denmez.
  Abonelik adayıdır; deneme boyunca herkese açık olduğu ekranda yazar, çünkü ücretsiz verilen şey sonradan habersiz paralı olmaz.
- **Burcun:** Güneş, Ay ve yükselenin yanında Merkür, Venüs ve Mars da anlatılır: nasıl düşünürsün, nasıl
  seversin, nasıl harekete geçersin. Kötüleyen söz yoktur, zorlanılan yan sevgiyle söylenir.
- **Tam harita:** Haritam sayfasında on gezegen ve yükselen gerçek yerlerinde, on iki ev ve aralarındaki açılarla çizilir. Bir
  gezegene dokununca çizgileri yanar, burcu, evi, derecesi ve öteki gezegenlerle konuşması anlatılır; satıra dokununca o gezegene
  geçilir. Harita baştan sona açıktır, parça parça kilitlenmez. Doğum saati yoksa ev, yükselen, derece ve o gün burç değiştiren gezegen
  yazılmaz. Uranüs, Neptün ve Plüton'un burcu yaşıtlarla ortaktır, bu söylenir.
  Haritanın altından "üçlüm" paylaşılır: Güneş, Ay ve yükselen burcun oyuncakları; doğum günü, saati ve yeri yazmaz, bilinmeyen burç konmaz.
- **Harita tablosu:** Haritam'dan "Bütün sayıları gör" ile açılır; uğraşan insan içindir. Gezegenler, yükselen, tepe noktası, Şiron ve düğümler
  dakikasıyla, on iki evin başlangıcı, açılar ve payları, kullanılan ev sistemi yazar. Her satır dokununca açıklanır. Doğum saati yoksa görünmez.
- **Bu ne demek?** Astroloji terimi geçen başlıkta küçük bir soru işareti durur; dokununca alttan bir pencere açılır: nedir, neden bakılır, sende
  ne anlatıyor. Hepsi "Astroloji sözlüğü"nde toplanır (Haritam, tablo ve "Nereden biliyoruz?"). Yeni bir terim ekrana girerse açıklaması da
  (`stars/terms.dart`, `ui/explain.dart`) onunla girer.
- **Ay düğümlerin:** Haritam'da. Güney düğümü "kolayına gelen", kuzey düğümü "büyüdüğün yön" diye anlatılır; "kader" ve "karma" denmez.
  Düğümlerin doğulan yere döndüğü ay hesaplanıp yazılır. Saat yoksa ev, o gün burç değiştiyse bölümün tamamı görünmez.
- **Yükselenini ara:** doğum saati olmayana Haritam'da açılır. Saat kaydırılınca o gün, o şehrin doğu ufkundan gerçekten çıkan burç
  oyuncağı ve Güneş yükselir. Günün vakti seçilince on iki burçtan birkaçı kalır. Karaktere bakıp "saatin bu" denmez, kullanıcının
  yerine saat yazılmaz; saatin nereden öğrenilebileceği söylenir.
- **Günün burç bilmecesi:** yorumda, her gün bir burcu anlatan bir söz ve üç burç oyuncağı durur; kişi hangisi olduğunu bulur.
  Yanlışta Pilo "bir daha bak" der. Puan, seri ve kayıt yoktur. Resmi arkadaşa sorulur; cevap ve kişisel bilgi resimde yazmaz.
- **Ay takvimi:** yorumdaki "Ay bugün nerede?" bölümünden açılır. Kullanıcı Ay'ı parmağıyla kaydırır, günler ve Ay'ın gerçek yüzü akar.
  Her günde Ay'ın burcu, burç değiştirme saati, kişinin haritasındaki evi ve boşlukta olduğu saatler yazar; yeni ay ve dolunayda
  o eve göre küçük bir öneri vardır. İyi ya da kötü gün denmez.
- **Gökyüzü yılın:** aralıktan ocağa yorumda, bütün yıl Zaman sayfasında açılır. Kişinin haritasına göre yılı sayfa sayfa gezdirir:
  Jüpiter'in evi (büyüdüğün yer), Satürn'ün evi (emek verdiğin yer), yılın en özel açısı (Satürn ve Jüpiter dönüşü, Uranüs karşıtlığı; yoksa en uzun aradan sonra dönen: "hayatında ilk kez tam"
  ya da en son kaç yaşında olduğu), Güneş'in doğum anındaki yerine döndüğü an ("gerçek doğum günün"), tutulmalar, retrolar ve ay ay günler. "İyi yıl, kötü yıl" ve olay tahmini yoktur. Paylaşılan resimde
  yalnızca iki konu yazar; burç, doğum günü ve tarih yazmaz. Doğum saati yoksa yavaş gezegenlerin dokunuşları gösterilmez.
- **Nereden biliyoruz?** Yorumda ve zaman çarkında açılır: neyin hesap, neyin gelenek olduğu ve neyi kimsenin bilemeyeceği yazar.
  Zaman çarkında ileri bir günde de bu söylenir.
- **Burç oyuncakları:** on iki burcun her biri Pilo'nun akrabası gibi yuvarlak, yüzü olan bir oyuncaktır (Başak bir buğday
  başağıdır). Yorumda ve "Burcun" ekranında kişinin burcu, Ay'ı, yükseleni ve gezegenleri onunla görünür; dokununca zıplar.
  Günün yorumu burç oyuncağıyla hikâye boyunda bir resim olarak paylaşılır: burç yazar; tarih, doğum günü ve gezegen açısı yazmaz.
- **Zaman çarkı:** Burcum'un "Zaman" sayfası. Kullanıcı on gezegenden birini tutup çevirir, zaman o gezegenin hızıyla akar:
  Güneş'in bir turu bir yıl, Satürn'ünki yirmi dokuz yıldır. Gezegenler o günkü gerçek yerlerindedir. Haritaya tam açı yapınca
  telefon tık eder, bırakınca çark o güne oturur. Her dokunuşun hayattaki öteki günleri de listelenir. Aralık doğumdan yüz yaşa kadardır.
  Kullanıcı bir güne kısa bir iz bırakır; aynı dokunuş geri gelince yazdığı ona aynen gösterilir ("bunu yazmıştın"). Kurallar: ne
  yaşanacağı söylenmez, iyi ya da kötü gün denmez, gelecek güne iz bırakılmaz, iz yorumlanmaz ve bildirimde içinden kelime yazmaz.
  Doğum saati yoksa Ay, yükselen ve yavaş gezegenler gösterilmez, nedeni yazar. Bu bir oyuncak kadar araçtır: astrolojiyle uğraşan
  insan cevabı okumaz, kendi eliyle bulur. Nedeni `docs/pazar-arastirmasi.md`'de.
- **Hava:** herkes bütün şehirlerin havasını içeren aynı dosyayı indirir, şehrini telefon seçer; konum kimseye
  gitmez. Söz burcun karakterine göre değişir (yağmur Yengeç'e ev, Yay'a macera). Dosya yoksa ya da eskiyse hava hiç
  söylenmez. Sabah bildirimi yalnızca yağmur, kar, fırtına ve aşırı sıcağı, yalnızca elindeki 60 saatlik tahmin o sabaha yetiyorsa
  söyler. Tahmin sürdükçe ana ekran aracında saati gelince yağmur ya da kar yağar, Pilo şemsiyesini açar; tahmin bitince ikisi de susar. Hangi şehrin
  havası olduğu bildirimde ve araçta da yazar: şehir seçilmemişse bu doğum şehridir ve kişi başka yerde yaşıyor olabilir. Fırtına ve siste şaka yapılmaz, yalnızca uyarı yazılır. Kaynak MET Norway, ekranda yazar.
- **Şehir:** kullanıcıdan her seferinde istenmez. "Konumumdan bul"a bir kez dokunup izin veren kişinin şehri, uygulama
  her açıldığında (en çok yarım saatte bir) sessizce yenilenir; izin penceresi kendiliğinden hiç çıkmaz, uygulama kapalıyken
  konum okunmaz. Listeden şehir seçmek bunu durdurur. Bulunan şehir o telefona aittir: yedeğe ve Drive'a girmez, iki telefon
  birbirinin şehrini değiştirmez. Hiç şehir seçilmemişse yorum ve Gökyüzü bölümü bunun doğum şehri olduğunu söyler. Konum izni sonradan kapanırsa son bilinen şehir kalır ve bu yazılır. İki şehrin ortasında bilinen şehir korunur, büyük ilçeler kendi iline bağlanır. Telefonun saati başka bir
  ülkeyi gösteriyorsa hava yerine "Neredeysen söyle" çıkar. "Konumu güncelle" yorumdaki hava bölümündedir.
- **Hafta şeridi** gelinen günleri gösterir. Kaçan gün, bozulan seri ya da kayıp yoktur.
- **Gökyüzü:** cevap verilen her gün bir yıldız olur, yedi yıldız sürpriz bir şekil
  çizer. Yıldıza dokununca o gün anlatılır. Yıldız kaybolmaz, kaçan gün gösterilmez.
- **Gökyüzü pulu:** paylaşılan her resim aynı aileden bir posta puludur: tırtıklı kenar, "Gökyüzü Postası" damgası, arkasında gerçek
  takımyıldız, önünde oyuncak, altta karşıdakine bir soru. Renk burcun elementinden gelir. Yeni resim `sky/stamp.dart` ile kurulur.
- **Paylaşım:** biten şekil hikâye boyunda bir resim olur ve telefonun kendi paylaşım
  menüsü açılır. Resimde doğum bilgisi, tarih ve enerji yoktur; yıldızlar bu yüzden tek renktir.
- **Düğmeli sabah bildirimi:** gökyüzü haberi, mektup ve özel gün dışında sabah bildirimi "Enerjin nasıl?" diye sorar; "Düşük, Orta, Yüksek"
  düğmesi seçimi kaydeder ve öğüt ikinci bildirimle gelir. Uygulama açılınca kart o enerjiyle bekler, cevap yine orada verilir. Cevaplanmış gün
  değişmez. Bileğe düşen bildirimde de aynıdır.
- **Hatırlatma:** ikinci günde bir kez teklif edilir, izin ancak "Haber ver"
  denince istenir. Telefonun kendisi çalar, sunucu yoktur. İki hafta açılmayan uygulama susar; tek istisna, kullanıcının kendi yazdığı mektubun döndüğü gündür.
- **Açılış saati:** Pilo saate göre selam verir ve o anın gerçek gökyüzünden tek bir şey
  söyler: güneşin doğuşu ve batışı, Ay'ın aydınlık yüzü, ufkun üstündeki parlak gezegen.
  Güneş ya da Ay, soru ekranında Pilo'nun
  çevresinde durduğu yerde ve gerçek evresiyle görünür. Aynı gün akşam açılınca da
  yeni bir söz vardır. Burada konum izni istenmez: gökyüzüne tutarken seçilen şehir, yoksa doğum şehri adıyla anılır, telefon başka
  saat dilimindeyse şehir adı ve konum gösterilmez.
- **Gökyüzüne tut:** telefon gökyüzüne çevrilince o yönde gerçekten duran gezegen ve yıldızlar
  görünür; Pilo aranan ışığa yön gösterir, bulununca sevinir ve onunla ilgili tek bir doğru
  bilgi söyler. İsteyen arka kamerayı açar: takımyıldızlar, gezegenler ve burçların yolu gerçek görüntünün üstüne çizilir. Pusula 10-15 derece şaşabildiği için kullanıcı çizgileri parmağıyla yerine iter; görüntü kaydedilmez. Ufkun altı da çizilir: ayağının altında duran Güneş, Ay ve gezegenler aranıp bulunabilir. Yolun üstünde o an yükselen burç ve kişinin doğduğu günkü Güneş'in yeri işaretlidir. Telefon yere bakıyorsa "yukarı kaldır" denir, nereye bakıldığı hep yazar. Şehir listeden seçilir ya da istenirse "Konumumdan bul" ile
  yaklaşık konumdan bulunur, yalnızca şehrin adı kalır (ayrıntı "Şehir" maddesinde). Uydurma yıldız
  çizilmez, gündüz yalnızca Ay aranır, Güneş'e bakılmaması söylenir. Pusulası olmayan
  telefonda gökyüzü parmakla kaydırılır.
- **Doğduğun an gökyüzü:** doğum anında, doğulan şehrin üstünde gerçekten duran yıldızlar, gezegenler
  ve Ay'ın o günkü yüzü yuvarlak bir haritada. Açılınca gökyüzü döne döne o ana gelir; parmakla
  çevrilir, bırakınca geri döner. Saat bilinmiyorsa 22.00 çizilir ve bu yazılır. Resmi
  paylaşılır; tarih yazmaz ama tarihin, saatin ve yaklaşık yerin hesaplanabileceği ekranda söylenir. Anlam yüklenmez.
- **Gökyüzü takvimi:** önündeki bir yılın gerçek gökyüzü olayları: Ay ve Güneş tutulması, gök taşı
  yağmuru, gezegenlerin yan yana gelişi. Telefonda, seçilen şehrin gökyüzüne göre hesaplanır; o şehirden
  görünmeyen olay yazılmaz, hiçbir olaya anlam yüklenmez. Hatırlatma açıksa o günün
  bildirimi olayı haber verir. Güneş tutulmasında koruyucu gözlük hep yazılır.
- **Gökyüzü anısı:** kullanıcı gökyüzünün fotoğrafını çeker ya da seçer; fotoğraf yavaşça beliren, Pilo'lu
  bir hatıra kartına dönüşür ve paylaşılır. Fotoğraf saklanmaz, telefondan yalnızca kullanıcı
  paylaşırsa çıkar; karttaki resimde konum bilgisi kalmaz. Yazı, seçilen fotoğrafta "bu gece" demez: ne zaman
  çekildiğini bilmeyiz. Bu karta canlı yıldız çizilmez: pusula 10-15 derece şaşar ve
  gece görüntüsü kararır, yani yanlış yeri doğru gibi gösterirdi.
- **İkiniz:** kullanıcı bir yakınının adını ve doğum gününü yazar; iki haritanın benzer ve
  farklı yanları yan yana gelir, ikiliye bir ad düşer ("Demli çay") ve resmi paylaşılır.
  İki haritanın gezegenleri arasındaki gerçek açılardan en belirgin üçü de anlatılır; saat yoksa yalnızca bütün gün geçerli olan açı yazılır.
  Saat yalnızca sonucu değiştiriyorsa sorulur; bilinmeyen burç yazılmaz. Birlikte geçen
  günler sayılır, bininci günlerde konfeti yağar. Ana ekranda her gün o kişi için küçük bir
  öneri vardır. Puan, yüzde ve "uyumsuzsunuz" yoktur. Resimde doğum günü, burç ve gün
  sayısı yazmaz.
- **Ay'a mektup:** kullanıcı kendine bir mektup yazar, zarf Ay'a uçar ve bir sonraki gerçek dolunayda
  geri gelir (en az bir hafta sonra). O güne kadar okunmaz, istenirse silinir. Ekranda Ay o gecenin gerçek
  evresiyle durur. Hatırlatma açıksa mektubun geldiği haber verilir, içinden tek kelime yazmaz. Aynı anda tek
  mektup yazılır (iki telefon eşitlenirse iki mektup yolda olabilir); okunanlar saklanır. Uygulama mektubu yorumlamaz. Paylaşım düğmesi yoktur: özeldir.
- **Pilo'yu uyut:** akşam sekizden sonra Pilo'nun uykusu gelir. Çemberi bir yıldıza asılı salıncak olur;
  kullanıcı parmağıyla yavaşça sallar, Pilo'nun gözleri kapanır, her sallanışta bir ışık yanar, sonunda ekran
  loşlaşır. Hızlı sallanırsa gözlerini açar. Yarım dakika sürer, "Salla" düğmesiyle de olur. O gece Pilo uyur
  görünür, sabah "Dün gece beni ne güzel uyuttun!" der (doğum günü gibi özel günlerde o günün sözü öne geçer). Uyutulmayan gece hiç söylenmez, sayılmaz. Kullanıcının
  uykusu hakkında hiçbir şey söylenmez. Yalnızca son gecenin tarihi telefonda durur.
- **Ana ekran aracı:** her gün, uygulama açılmasa bile, o günün burç yorumunun başlığını gösterir. Asıl boyu dört
  uygulama kadardır; isteyene geniş boy, orada yorumun kendisi ve gezegenlerin o günkü gerçek yönleri de durur.
  Araç bir kutu değil bir sahnedir: Pilo tepede durur, gökyüzü sabah, öğle, akşam ve gece değişir, gece Pilo uyur.
  Üstte Ay'ın burcu yazar. Kart cevaplanınca Pilo o günün enerjisine girer. İki haftalık yorum önceden hazırlanır.
  Kullanıcının burcu, doğum tarihi, saati ve cepteki işler araca yazılmaz; yağışta şehrin adı yazar. Ücretsizdir: uygulamayı her gün hatırlatan odur.
- **Yedek:** hesap yoktur. "Dosyaya kaydet" her şeyi tek dosyaya yazar, kullanıcı istediği yere
  koyar; ilk ekrandaki "Daha önce kullandım" geri getirir. Bozuk ya da yabancı dosya hiçbir şeyi
  değiştirmez. Android'de telefonun şifreli Google yedeği de kullanılır ve yeniden kurunca
  bilgiler kendiliğinden döner; şifrelenemiyorsa kopya çıkmaz.
  Dosya, buluta bağlanmak istemeyenler içindir.
- **Eşitleme:** "Google ile devam et" isteğe bağlıdır ve ilk ekranda zorunlu değildir. Aynı
  kişinin iki telefonu birbirini ezmez: her gün, iş ve kişi ayrı ayrı birleşir, sonra
  değişen kazanır; yalnızca cevaplanmış gün, yarım kalmış karta hiçbir zaman yenilmez. Hepsini silmek buluttaki kopyayı da siler. Depo tek bir arayüzün
  (`Cloud`) arkasındadır; büyürsek yalnızca o parça değişir.
- **Ay özeti:** "Bu ayın özeti" ayı renklerle gösterir ve "Uygun" denen öğütleri saklar.
  Yalnızca cevapların gösterdiğini söyler: üç günden az cevapta ya da eşitlikte yorum
  yoktur. Kaçan gün sayılmaz.
- **Ay ve enerjin:** Günlerim'de. Kişinin bütün günleri, o gün Ay'ın bulunduğu elemente göre dört çubukta durur. Her elementte beş gün
  birikmeden karşılaştırma yapılmaz; bağ yalnızca rastlantıyla zor açıklanıyorsa ve "tesadüf ya da kendi ritmin de olabilir" denerek söylenir. Bağ yoksa bu da
  açıkça yazılır: uygulama astrolojiyi kişinin kendi kaydıyla sınar.
- **Özel günler:** doğum gününde ve yılın ilk günü Pilo parti şapkası takar, konfeti
  yağar; dolunay gecesi gökyüzüne bakar. Hepsi takvimden ve gerçek gökyüzünden,
  telefonda hesaplanır.
- **Gündüz ve gece:** kullanıcı "Ayarlar" ekranında Otomatik, Gündüz ya da Gece
  seçer; seçim telefonda kalır. Bir görünümün bütün zeminleri aynı açıklıkta ve aynı
  canlılıktadır, yalnızca rengin tonu değişir; böylece hiçbir ekran ötekinden daha çok
  bağırmaz. Canlı renk yalnızca Pilo'da, onun eşyalarında ve ana butondadır. Gece
  kutular zeminin aydınlanmış hâlidir ve Pilo ışık verir.
- **3B görseller** `tool/art/` içinde Blender ile üretilir (`pilo.py`, `props.py`, `signs.py`,
  `planets.py`, `icon.py`), anahtar kareler olarak pakete girer; aradaki hareketi telefon tamamlar (`ui/film.dart`), böylece ekranın hızında akar. Telefonda 3B motor
  yoktur: hızlı açılır, pil yemez. Hepsi bizim; dışarıdan görsel alınmaz.
- **Kod:** renkler ve ortak parçalar `lib/src/ui/mood.dart` ve `toy.dart` içinde;
  ekranda sabit renk yerine `Mood.of(context)` kullanılır. Yeni ekran
  `StepScreen`, `PushButton`, `PiloSays` ve `Art` ile kurulur.
- **Yazı:** başlık Baloo 2, metin Nunito (ikisi de OFL lisanslı, pakette).
- "Hareketi azalt" açıksa animasyonlar durur. Yazı en çok iki
  kat, büyük başlıklar 1,5 kat büyür; hiçbir kelime ortadan bölünmez.

Duolingo örnektir, kopya değil: ondan yalnızca "tek adım, tek buton" fikri alındı.

## Kullanıcı ne yaşar?
- **İlk gün:** Pilo karşılar, doğum bilgisi alınır, hemen ilk kart açılır.
- **Her sabah (20 saniye):** boncuğu kaydır, kartı fırlat, öğüdü oku, cevap ver,
  damga insin. Seçimler her gün aynı yerde, isimler ve konu değişir.
- **Aynı gün yeniden açınca:** özet durur; damga yeniden inmez, iş çıkmaz.
- **Birkaç gün gelmeyince:** hiçbir şey sorulmaz, suçlanmaz; o günün kartı bekler.
- **Bir ay sonra:** gökyüzünde birkaç şekil birikir. Aynı enerji hep seçilse bile
  bir öğüt genellikle 54 gün sonra geri gelir; ölçülen en kısa ara 24 gün.

## Aşamalar
1. **Günlük kart (bitti):** doğum bilgisi, enerji kartı, günlük kart, geri bildirim.
2. **İki platform ve deneme (paylaşım, hatırlatma, ay özeti, ana ekran aracı bitti):** uygulama iPhone ve
   Android'de aynı çalışır. Sonunda 50-100 kişilik deneme. Soru: 7 gün sonra hâlâ
   açıyorlar mı?
3. **Mağaza ve lansman.** İki mağaza birlikte.
4. **Abonelik.** Deneme iyi giderse. Ücretsiz kalanlar:
   günlük burç yorumu, önündeki yedi gün, günlük kart, Pilo'nun cebi, gökyüzü, gökyüzüne tut, takvim, doğduğun an, İkiniz, Ay'a mektup, zaman çarkı, tam harita, Ay takvimi, gökyüzü yılın, Pilo'yu uyut, paylaşım ve ana ekran aracı. Abonelik adayı önündeki otuz gündür (ay özetinin yerine sınanır); yapay zekâ
   kullanılmaz.
5. **Akıllı saat.** İki adımda, yalnızca 18+ ve isteyene:
   - *Saatten veri (yazıldı):* uyku, iPhone'da Apple Sağlık'tan, Android 14 ve sonrasında Health Connect'ten
     okunur. Çoğu saat markası bu ikisine yazar, bu yüzden marka marka bağlantı gerekmez.
     Dün gece, kişinin kendi son iki haftasıyla karşılaştırılır: 45 dakikadan çok fark varsa kısa ya da uzun sayılır. **Uyku tek
     başına boncuğu oynatmaz**, yalnızca süresi söylenir: iyi uyuyanın da morali bozuk olabilir. Sabah "Moralin nasıl?" sorulur,
     boncuğun yerini moral belirler, uyku yalnızca yumuşatır (keyifsiz ama uzun uyuyan "Orta"da başlar). Beş gecelik kayıt yoksa
     uyku hiç karışmaz. Bölünen gece toplanır; saat ve telefon farklı yazarsa yalnızca kaydı en çok
     olan sayılır. Sabah beşten önce ve doğum günü, yılbaşı, dolunay gibi günlerde boncuğa dokunulmaz: o günün sözü önde gelir.
     Son sözü kullanıcı söyler. "Ayarlar"da açılır, onay ayrıca sorulur. Uyku süresi hiçbir yere
     yazılmaz, yedeğe, Drive'a ve paylaşıma girmez; uykunun iyi ya da kötü olduğu söylenmez.
   - *Saati olmayana:* sabah beş ile on iki arasında önce "Moralin nasıl?" (Keyifsiz, İdare eder, Yerinde), ardından "Nasıl
     uyudun?" (Az, Her zamanki gibi, Uzun) sorulur. Cevaplar hiçbir yere yazılmaz, boş bırakılabilir.
   - *Saatte Pilo:* bilekten enerji seçmek, günün öğüdünü görmek, kadranda gerçek Ay. Kullanıcı 27 Aralık'ta öne aldı. Apple Watch uygulaması yazıldı, gerçek saatte denenmedi.
     Önce düğmeli bildirim, sonra Apple Watch, sonra Wear OS; aynı depoda. Kararlar ve sıra: `docs/saat-plani.md`.

## Yapmayacaklarımız
Sohbet botu, fal, gelecek tahmini, teşhis, reklam, kullanıcı verisi satışı.

## Yayından önce kullanıcıya düşenler
Apple geliştirici hesabı, gizlilik metnine yazılacak iletişim adresi ve metnin web adresi, uygulama kimliğinin (`app.pilo.ay`) ve iPhone'daki uygulama grubunun (`group.app.pilo.ay`) hesaba kaydı,
avukat görüşü (KVKK, 16+ yaş sınırı, 18 yaş altına abonelik, aydınlatma metni, "fal" mevzuatı, İkiniz'de üçüncü kişinin bilgisi), fiyat onayı.
