# Astro: geçmiş ve sıradaki işler

Son güncelleme: 28 Aralık 2026. Geliştirme dalı `develop`; `main` 24 Aralık'ta
onunla eşitlendi. Birleştirme Claude'da; CI yeşilken yapılır.

## Kullanıcının istedikleri
- Telefonda her gün açılan bir "uygulama arkadaşı". Akıllı saat varsa veri oradan
  gelir. Hızlı olur, yormaz, veri toplaması çok kolay olur.
- Pazarlama her kararda düşünülür: "insanlar bunu nasıl kullanır, neden paylaşır?"
- Proje Claude Code ile sürekli gelişir: kendi hatasını arar, kendini eleştirir,
  hep test eder.
- Çok soru sorulmasın. Kullanıcı yalnızca gerçekten gerektiğinde devreye girer.
- Hukuki risk düşük kalsın. Yapay zekânın kötü öğüt vermesi, kandırılması ya da
  gerçek olmayanı gerçek gibi sunması istenmiyor.
- Görünüm: ilk sade arayüz "berbat, çocuk projesi gibi" bulundu. Çok sayıda 3B
  görsel ve animasyon, Duolingo gibi basit ve yönlendiren bir akış istendi.
- Beğendiği tarz (kopyalanmayacak): dokunulan şeyin fiziksel tepki vermesi. Örnek:
  yanlış kodda domino gibi devrilen kutular, sapan gibi gerilen şifre alanı.

- Pilo ve bugünkü görünüm çok beğenildi (22 Aralık 2026). Asıl hedef keyif: görsel ve
  animasyonda usta bir 3B sanatçısı ve oyun tasarımcısı gibi çalışılması istendi.

## Neler oldu
1. **Başlangıç (Ocak 2026):** iki ayrı temel vardı. Bu depo boş ekranlı bir Flutter
   uygulamasıydı ve sahte uyku verisi (hep 7,25 saat) dönüyordu. `astro_backend`
   ise doğum haritası hesaplayan bir Node.js sunucusuydu. Aralarında bağ yoktu.
2. **Ev hatası:** `astro_backend` 1. evi atlıyor, bütün evleri bir kaydırıyordu.
   Oradaki aynı adlı dalda düzeltildi (`9848d72`, 3 test); `main`'e alınmadı.
3. **Yön seçimi:** kullanıcı "önce Türkiye" ve "beden karar versin" dedi.
4. **Günlük kart:** sunucusuz, telefonda hesaplayan sürüm yazıldı. Sahte veri
   dönen kod silindi (git geçmişinde duruyor).
5. **Yaş:** 18+ kullanıcı kaybettirdiği için 16+ yapıldı; Apple Health 18+ kaldı.
6. **"Seçimimi değiştir"** eklendi.
7. **Pilo ve 3B arayüz:** bütün ekranlar adım adım akışa çevrildi. Bağımsız denetim
   saati bilinmeyen doğuma 12:00 yazıldığını buldu; düzeltildi, testi var.
8. **iPhone simülatörü (22 Aralık 2026):** bütün ekranlar iPhone 17'de (iOS 26.5)
   gezildi. Düzeltilenler, hepsinin testi var: Pilo'nun çevresindeki soluk kutu,
   büyük yazıda bölünen kelimeler ve yapışan gün adları, klavyenin köşelerinde
   görünen krem zemin, şehir aramasında otomatik düzeltme, İstanbul'un ilk sırada
   olmaması, alt kenarda kesilen listeler, kaydırınca grileşen "Haritam" başlığı,
   VoiceOver'ın üç harita kutusunu tek parça okuması. Flutter, iOS projesini
   kendisi güncelledi: en düşük sürüm artık iOS 15.
9. **Dokunma (22 Aralık 2026):** enerji çemberdeki boncukla seçiliyor, günün kartı
   sapanla açılıyor, cevaptan sonra haftaya damga iniyor. Var olan görsellerle
   Flutter'da çizildi; yeni 3B görsel gerekmedi. Üç kart düğmesinin yerini aldı:
   seçim artık butona basınca kaydediliyor, boncuk oynamadan buton açılmıyor.
10. **Pilo canlandı (22 Aralık 2026):** öğütte kartı uzatıyor, cevaptan sonra ve
   dokununca çemberi başının üstünde çeviriyor (`give`, `cheer`). Bağımsız inceleme
   gece yarısı dünkü seçimin yeni güne yazılabildiğini ve boncuk hızlı gidip
   gelince yanlış enerjinin kaydedildiğini buldu; ikisi de düzeltildi, testi var.

11. **Gökyüzü ve içerik (22 Aralık 2026):** her cevap bir yıldız, yedi yıldız bir
   şekil (12 şekil). Amaç, suçlamadan "yarın ne çıkacak?" dedirtmek. Pilo'ya göğe
   bakan `gaze` pozu eklendi. Öğüt 72'den 216'ya, gökyüzü metni 24'ten 48'e çıktı.
12. **Gündüz ve gece (22 Aralık 2026):** kullanıcı renkleri "çarpık" buldu, koyu tema
   istedi. Ekranı kaplayan doygun turuncu ve yeşil kalktı; zeminler aynı açıklıkta
   seçildi, gece görünümü yıldızlı gökyüzünden türetildi. Pilo ve kart renkleri
   beğenildiği için değişmedi. Simülatör, kapalı butonun rengi iki kez bindiği için
   yazısının solduğunu gösterdi; düzeltildi, testi var.
   Bağımsız inceleme, "Seçimimi değiştir"in o günün yıldızını sildiğini buldu: artık
   eski cevap, yenisi verilene kadar saklanır. Açılış ekranı telefonun ayarına uyar,
   uygulamadaki seçime değil; bunu işletim sistemi çizdiği için kabul edildi.

13. **Paylaşım, hatırlatma ve yayın hazırlığı (22 Aralık 2026):** biten şekil resim
   olarak paylaşılıyor (`share_plus`), sabah hatırlatması telefonda kuruluyor
   (`flutter_local_notifications`); ikisi de simülatörde denendi, bildirim gerçekten geldi.
   Uygulamaya gizlilik metni (`assets/gizlilik.txt`), Apple gizlilik bildirimi ve Türkçe
   sistem menüleri eklendi. iPad'de hiç denenmediği için uygulama yalnızca iPhone için.

   Bağımsız inceleme 10 bulgu verdi, hepsi düzeltildi: elle kurulan saatin teklifle
   sıfırlanması, izni kapatılınca açık görünen anahtar, tek hatada susan plan gibi.
14. **Ay özeti (23 Aralık 2026):** haftaya dokununca açılır. Öğüt, "Uygun" denince
   kelimesi kelimesine saklanır; önceki günlerin öğüdü bu yüzden listede yoktur.

15. **İki platform (23 Aralık 2026):** kullanıcı Android'i de baştan istedi, akıllı saati
   sonraki aşamaya koydu. Android'e uyarlanan simge eklendi (`icon.py` üretir). CI,
   APK'yı üç gün saklar; Java olmayan bilgisayarda emülatöre oradan kurulur.
   Emülatörde (Android 16) baştan sona gezildi: açılış, akış, geri tuşu, koyu tema,
   izin ve gerçek bildirim çalışıyor. Bulunan hata: dünden açık kalan sayfa yeni günün
   kartını örtüyordu; iki platformda da düzeltildi. Android hatırlatmayı bir saate kadar
   geciktirebilir; kesin saat izni alarm uygulamalarına özgü olduğu için istenmedi.
16. **Özel günler (23 Aralık 2026):** `party` pozu, konfeti, dolunay (`occasion.dart`).
   Bağımsız inceleme, gece yarısından sonra dönünce yarım kalan doğum bilgisi
   düzeltmesinin silindiğini ve doğum gününün kilit ekranında göründüğünü buldu;
   ikisi de düzeltildi, testi var. Dolunay on altı yıl boyunca başka bir hesapla
   karşılaştırıldı, fark yok.

17. **Açılış saati (23 Aralık 2026):** kullanıcı istedi. `sky_now.dart` güneşi, Ay'ı ve
   gezegenleri doğum şehrinin ufkuna göre hesaplar; İstanbul'un yayımlanmış gün doğumu ve
   batımıyla 5 dakika içinde uyuşur. İlk kartta çemberi anlatan söz kalır. Test,
   söz uzayınca çemberin parmağın altından kaydığını buldu; en uzun söz kadar yer ayrıldı.
   İki bağımsız inceleme yapıldı. Hesap doğru çıktı: 97 şehirde başka bir hesapla fark en
   çok 4 saniye. Kusurlar sözde ve yerleşimdeydi, testleri var: küçük ekranda başlığın
   arkasına giren Güneş, başka şehirde yanlış kalan "Ay gökyüzünde", 15 dakika yuvarlanan
   süre, Venüs'ün yanında karışan Jüpiter, güneş battıktan sonra "İyi günler".

18. **Ana ekran aracı (23 Aralık 2026, görünümü 39. maddede değişti):** paket kullanılmadı; `home_widget.dart` günün
   biten kartını yerli koda verir (`ios/PiloWidget/`, `PiloWidget.kt`). iPhone'da
   uygulama grubu `project.pbxproj` içindeki `APP_GROUP` ayarından gelir. Yazı tipi
   dosyalarının içindeki ad farklıdır: Swift'te "Baloo2-Regular" ve "Nunito-ExtraLight"
   yazılır. Android araçlarında kendi yazı tipimiz kullanılamaz, telefonunki kullanılır.
   Emülatörde gerçek gece yarısı ve saat dilimi değişimi denendi: Android kartı en geç on
   dakikada çevirir. Bağımsız inceleme altı kusur buldu, hepsi düzeltildi; en önemlisi
   "renkli" iPhone ana ekranında Pilo'nun yüzünün kaybolmasıydı.

19. **Kenardan geri (23 Aralık 2026):** iPhone'da sol kenardan kaydırmak bir adım geri
   götürür (`BackSwipe`). Sayfa parmağı izlemez; adımlar ayrı sayfa değildir.

20. **Deneme hazırlığı (23 Aralık 2026):** Apple geliştirici hesabı henüz yok, bu yüzden
   deneme Android'le başlar (`docs/deneme.md`). CI her derlemeyi ayrı anahtarla
   imzalıyordu: güncelleme kurulamaz, uygulama silinince kullanıcının yıldızları giderdi.
   Artık `deneme-…` etiketi tek ve kalıcı anahtar ister, sürüm numarası her derlemede artar.
   Anahtar kullanıcının onayıyla oluşturuldu: aslı kullanıcının bilgisayarında, depo
   dışında; kopyası GitHub gizli ayarlarında. `deneme-0` derlemesi bu anahtarla imzalandı.

21. **Kalıcı kimlik (23 Aralık 2026):** kullanıcı `app.pilo.ay` seçti; iki platformda aynı.
   Telefonda görünen ad "Astro" olarak kaldı. Eski kimlikle kurulu kopyalar ayrı uygulama
   sayılır, verileri taşınmaz.

22. **Pilo'nun cebi (23 Aralık 2026):** kullanıcı "benim ne işime yaradı bu?" dedi: öğütler
   genel kalıyordu ve hiçbir şey onu şaşırtmamıştı. Yayın hazırlığı durdu, önce işe yarayan
   özellikler geliyor. İlki, kullanıcının kendi işini o günün enerjisine göre veren cep.
   İçerik kuralı 1 bunun için değişti: serbest metin yalnızca burada var ve yorumlanmaz.
   Bağımsız inceleme sekiz kusur buldu, hepsi düzeltildi; en önemlisi "Geri al"ın
   arada eklenen işi silmesi ve silinen bilgileri geri yazabilmesiydi.

23. **Günün yükü (23 Aralık 2026):** kullanıcı istedi: yapılan iş puan olsun, Pilo ağır günde
   "rahatla", hafif günde "kitap oku" desin, ama astrolojiden kopmasın. 12 ev, 3 yük, 72 söz
   (`load.dart`).

24. **Göğe tut (23 Aralık 2026):** paket kullanılmadı; iPhone'da CoreMotion, Android'de iki
   algılayıcı okunur (`look_up.dart`, `Compass`). Yerler ve şehirlerin pusula sapması
   `tool/sky_data.py` ile üretilir; PyEphem ile karşılaştırılan testi var. Yıldız yerleri 2027
   içindir, on yıl sonra bile fark gözle görülmez.
   **Gerçek telefonda denenmedi:** simülatörde pusula yok, yalnızca parmakla kaydırma görüldü.

25. **İkiniz (23 Aralık 2026):** `lib/src/features/two/`. Pilo'ya lavanta renkli bir arkadaş
   çizildi (`duo`). 10 ikili adı, 16 karşılaştırma ve 36 günlük öneri var. Gün sayısı resme
   konmadı: ondan doğum günü hesaplanabilirdi.

26. **Konumumdan bul (23 Aralık 2026):** kullanıcı önerdi, hata payı azalsın diye. İsteğe
   bağlıdır ve yalnızca "Göğe tut"ta sorulur; paket yok (`Where`). Yalnızca yaklaşık konum
   istenir: gök için şehir düzeyi yeter, asıl hata payı pusuladadır.

27. **Yedek (23 Aralık 2026):** kullanıcı "uygulama silinince her şey gidiyor" dedi. İlk
   adım olarak dosya yedeği yapıldı; kullanıcı bunu yetersiz buldu, asıl çözüm hesaptır (`backup.dart`, `file_selector` paketi). Aynı gün internet ve yapay
   zekâ yasağının kendi isteği olmadığını söyledi; sohbet botunu yine tehlikeli buluyor.
   Karar `docs/design.md` tablosunda: içerik internetten inebilir, kullanıcı bilgisi çıkmaz,
   yapay zekâ yalnızca hazırlıkta kullanılır.

28. **Eşitleme (23 Aralık 2026):** kullanıcı, verinin kişinin kendi bulutunda durmasını onayladı.
   `merge.dart` her günü, işi ve kişiyi ayrı birleştirir; `sync.dart` buluşmayı yönetir,
   `cloud.dart` Drive'la konuşur. Google'ın iPhone parçası ad ve
   e-posta iznini kendiliğinden ekler; uygulama bunları kullanmaz ve saklamaz. Simülatörde sahte bulutla
   görüldü, gerçek hesapla deneme 30. maddede. Düğme, uygulama `--dart-define=GOOGLE=true`
   ile derlenmedikçe görünmez: kimlik yokken iPhone'da uygulamayı kapatırdı.
   Bağımsız inceleme on iki kusur buldu, düzeltildi. En önemlileri: başka hesap seçilince iki
   kişinin verisinin karışması (artık her kopyanın bir kimliği var, uymuyorsa durup sorar) ve
   silinen bilgilerin geri gelmesi. Bilinen sınır: iki telefon aynı saniyelerde çalışırken
   biri her şeyi silerse öteki kopyayı geri yazabilir; Drive bunu önleyecek kilit sunmaz.
   Android'de hesap değiştirme ve iptal gerçek cihazda denenmeli.
29. **Yorumsuz kod (23 Aralık 2026):** kullanıcı yayına giden kodda yorum satırı istemiyor.
   Hepsi silindi, önemli nedenler `docs/teknik-notlar.md`'de; `comments_test.dart` geri
   gelmesini önler. Yayınlanmayan `macos`, `linux`, `windows`, `web` ve Xcode'un kendi yazdığı
   proje dosyaları olduğu gibi duruyor.

30. **Google kimlikleri (23 Aralık 2026):** kullanıcının hesabında "Astro" projesi açıldı; Drive
   erişimi, iPhone ve Android kimlikleri hazır. Kimlikler gizli değildir, depoda durabilir.
   Google bu izni "hassas olmayan" sayıyor. Giriş ekranı simülatörde açıldı. Proje "deneme"
   durumunda: yalnızca listeye eklenen hesaplar girebilir. Düğme bu yüzden yalnızca `deneme-…`
   derlemelerinde görünür. Android kimliği asıl imza anahtarına bağlıdır, PR derlemelerinde
   Google girişi çalışmaz.
   İlk gerçek giriş iPhone simülatöründe yapıldı; hesabın Drive'ı dolu çıktı. Bu, iki hata
   gösterdi: tutulmayan "yer açınca denerim" sözü ve dolu Drive'da silinemeyen kopya. İkisi de
   düzeltildi. İkinci bir hesapla kayıt çalıştı ve uygulama yeniden
   açılınca bağlantı sürdü. Uygulama silinip kurulunca doğum bilgisi ve günler
   birebir geri geldi. "Bütün bilgilerimi sil" hatasız bitti; Drive'daki dosyaya ayrıca
   bakılmadı. Bunların hepsi iPhone simülatöründe; Android'de hiç denenmedi.

31. **Gökyüzü takvimi ve gökyüzü anısı (23 Aralık 2026):** `sky_events.dart` bir yılın tutulma,
   gök taşı yağmuru ve gezegen buluşmalarını şehrin gökyüzüne göre hesaplar; PyEphem'le dakikası dakikasına
   uyuştu. 2 Ağustos 2027 öğlen İstanbul'da Güneş'in çapının üçte ikisi örtülecek: tanıtım için
   iyi bir gün. Kamera kullanıcının fikriydi: canlı görüntüye yıldız çizmek pusula hatası yüzünden
   yanlış olurdu, onun yerine fotoğraf hatıra kartına dönüşüyor (`image_picker`). Kullanıcı metinlerde
   "gök/göğü" yerine "gökyüzü" istedi; testi var, yalnızca "gök taşı" kalır.
   Bağımsız inceleme on iki kusur buldu, düzeltildi. En önemlileri: Android'de seçilen fotoğrafın bir
   kopyasının geçici klasörde kalması, Güneş tutulması günü "yukarı bak" denmesi, dolunay sözünün
   Ay tutulmasını örtmesi ve gök taşı yağmurlarının yarım gün erken hesaplanması (yayımlanan tarihler
   2000 yılının gökyüzüne göredir). Bilinen sınır: Android, kamera açıkken uygulamayı kapatırsa fotoğraf
   gelmez, yeniden çekmek gerekir.
   `main`'e birleştirme ve sürüm yönetimi artık Claude'da, yeter ki güvenlik sorunu olmasın.

32. **Android denemesi (24 Aralık 2026):** imzalı `deneme-1` emülatörde açıldı. Android'in yedeği
   çalışıyor: uygulama silinip kurulunca doğum bilgisi geri geldi (Android'in deneme deposuyla;
   gerçek Google yedeğiyle değil). Google'ın hesap penceresi Astro adıyla açılıyor, vazgeçmek temiz; hesapla giriş
   denenmedi, emülatörde hesap yok. "Dosyaya kaydet" yalnızca paylaşım menüsü açıyordu, telefona
   kaydetme seçeneği yoktu: `Keep.kt` eklendi. CI Java 21 kullanır: 17'de `image_picker`'ı
   denetleyen araç çöküyordu.

33. **Doğduğun an gökyüzü (24 Aralık 2026):** `birth_sky.dart`. "Göğe tut"un 97 gerçek yıldızıyla çizilir;
   yıldız yerleri 2027 içindir, 1920 için bile fark bir buçuk derecedir, haritada görülmez. İlk gün
   "Haritan hazır!" ekranında ve "Haritam"da açılır.
   Bağımsız inceleme dokuz kusur buldu, düzeltildi. En önemlileri: Ay'ın aydınlık yüzünün Güneş'e değil
   haritadaki düz çizgiye bakması, saat bilinmezken resmin yine de "ben doğduğumda" demesi ve haritaların
   yarısında bir gezegenin adsız kalması. Resimden tarih, saat ve yaklaşık yer hesaplanabilir; ekranda yazar.

34. **Ay'a mektup (24 Aralık 2026):** `lib/src/features/mail/`. Kullanıcının uygulamaya yarın değil, bir ay sonra da
   dönmesi için gerçek bir neden: kendi yazdığı mektup dolunayda geri gelir. Zarf, var olan `h03` görselidir.
   Aynı gün Android emülatöründe PR 22'nin derlemesiyle denendi: "Dosyaya kaydet" telefonun kaydetme penceresini
   açıyor, dosyadan geri yükleme, fotoğraf seçme, kamera ve resim paylaşma çalışıyor; çekilen fotoğraf galeride
   kalmıyor. Emülatör 2 GB bellekle dosya penceresini çizemiyor: `-memory 4096` ile açılmalı, internet kapatılmalı.
   Bağımsız inceleme on bir kusur buldu, onu düzeltildi (on birincisi bilerek kaldı). En önemlileri: eşitlemede eski sürümün mektubu
   buluttan silmesi, iki haftadan uzak mektubun haberinin hiç kurulmaması ve çift dokunuşun mektubu iki kez göndermesi.

35. **Pilo'yu uyut (24 Aralık 2026):** `lib/src/features/sleep/`. Uygulamaya akşam için de tatlı bir neden: sabah kart,
   akşam salıncak. Sallanma gerçek bir sarkaç gibi hesaplanır (`swing.dart`), el yay gibi izlenir ki ekranın
   sıçramalı bildirdiği dokunuş hızlı sanılmasın. Gözlerin sekiz hâli tek karelik resimdir (`doze0`-`doze7`), uyuyan Pilo
   nefes alır (`sleep`). Bağımsız inceleme on kusur buldu, düzeltildi; en önemlisi düğmeye hızlı basınca Pilo'nun
   yıldızın üstünden aşıp dönmesiydi.

36. **Saatten uyku (24 Aralık 2026):** `lib/src/features/watch/`. Akıllı saatin ilk adımı: sabah boncuk, dün geceki
   uykuya göre yerinde hazır durur. Paket yok; iPhone'da HealthKit, Android 14+'ta sistemin Health Connect'i okunur.
   Kıyas herkese aynı bir sayıyla değil, kişinin kendi iki haftasıyladır. iPhone simülatöründe gerçek Apple Sağlık
   verisiyle çalıştı ve bir hatayı gösterdi: açılışta yazı "Düşük" derken boncuk ortada kalıyordu; testi var.
   Bağımsız inceleme dokuz bulgu verdi. En önemlileri: bölünen gecenin yalnızca uzun parçasının sayılması, önerilen
   enerjiye dokunmanın seçim sayılmaması ve doğum günü şapkasının kaybolması; düzeltildi, testleri var.
   Mağaza riski: Apple ve Google sağlık verisini "sağlık ve iyi yaşam" için ister, burç uygulamasına hayır diyebilir.
   Gerçek saatle ve Android'de hiç denenmedi.
   `main` aynı gün ilk kez bugünkü sürüme getirildi. Telefona kurulum yarım kaldı: iPhone'da Geliştirici Modu menüsü
   görünmedi. Ücretsiz Apple hesabı uygulama grubunu imzalamıyor, ana ekran aracı o imzayla kartı gösteremez.
   Testler nedensiz takılırsa önce diskteki boş yere bakılmalı: dolu diskte `flutter test` hata vermeden bekler.

37. **Pilo'nun sesi (24 Aralık 2026):** kullanıcının fikri: dokunuşlar oyuncak gibi ses versin, boncuk titresin.
   `lib/src/ui/voice.dart`, 20 küçük ses, hepsi bizim. Sesler bilgisayarda çizime ve ölçüme bakılarak ayarlandı;
   gerçek kulakla ve gerçek titreşimle kullanıcı denemeli. Kurallar `docs/design.md`'de.
   Bağımsız inceleme dokuz kusur buldu, düzeltildi: pusula titreyince tekrar tekrar çınlama, uygulamaya dönünce
   kendiliğinden çalan sesler, duran boncuğun titremesi. iPhone'daki ilk yöntem kulaklık takılıyken hoparlörden
   çalıyordu; değişti, kulaklıkla gerçek telefonda denenmeli.
   Sonraya yazılan fikirler: Pilo'yu okşamak (parmağı üstünde gezdirince gözlerini kısması), uzun basınca
   çemberini kapıp kaçması, telefonu sallayınca başının dönmesi, uzun süre dokunulmayınca esnemesi, mevsime göre
   küçük aksesuar (atkı, güneş gözlüğü).

38. **Burç yorumu (24 Aralık 2026):** kullanıcı astroloji tarafını zayıf buldu: insanlar uygulamayı burçları sevdikleri için
   indirecek, geri kalanı yan tat. Harita hesaplanıyordu ama kullanıcıya burcu hiç anlatılmıyordu.
   `lib/src/features/stars/`: günün en belirgin gezegen açısı (yalnızca tam olduğu gün), Ay'ın burcu, aşk, iş ve enerji
   evleri, 12 burcun karakteri, Merkür retrosu, gerçek yerlerle çizilen çember. Yaklaşık 350 yeni cümle. Bildirim ve
   ana ekran aracı artık günün yorumunu gösterir; araç iki haftalık yorumu önceden alır, uygulama açılmasa da değişir.
   Yasak kelime listesindeki "hisse" artık "hissetmek" fiiline takılmaz.
   İstekler bundan sonra `docs/istekler.md`'de izlenir: kullanıcı konuşulanların unutulduğunu hissetti.

39. **Yeni ana ekran aracı ve hava (24 Aralık 2026):** kullanıcı aracı büyük ve acemi buldu. Artık dört uygulamalık bir
   sahne; iPhone'da SwiftUI, Android'de tek resim olarak çizilir (`Scenery.kt`, uygulamanın kendi yazı tipiyle).
   iPhone'un başlık yazı tipi `tool/widget_font.py` ile üretilir: Baloo 2'nin satır aralığı orada kısılamıyordu.
   Hava `lib/src/features/weather/`: dosyayı `tool/weather.py` hazırlar, `weather.yml` yayınlar. İletişim
   adresi `WEATHER_CONTACT` gizli ayarındadır; zamanlanmış iş yalnızca `main`'den, üç saatte bir çalışır. Dosya `hava` dalındadır.
   İlk gerçek dosya 97 şehrin hepsini getirdi, simülatörde görüldü. GitHub'ın dosya adresi çok kullanıcı için değildir:
   lansmandan önce dağıtıma uygun bir yere taşınmalı. GitHub Pages olmaz: kuralları ticari iş için kullanımı yasaklıyor (26 Aralık'ta bakıldı). GitHub, 60 gün hareketsiz depoda zamanlanmış işi durdurur.
   Burç yorumunu ayrı bir ajan PyEphem'le karşılaştırdı: gezegen yerleri doğru. Bulduğu yanlış sözler düzeltildi: Merkür
   retrosunun bir gün geç bitmesi, saatsiz doğumda Satürn ve Jüpiter'in gününün bilinememesi, Ay'ın gün içinde burç değiştirmesi.

40. **Burç oyuncakları ve paylaşılan yorum (24 Aralık 2026):** on iki burç için Pilo ailesinden oyuncaklar (`tool/art/signs.py`),
   günün yorumunu hikâye boyunda resim yapan `reading_card.dart` ve ortak `ShareButton`. Burç adı kullanıcının kendi
   seçimiyle paylaşılır; tarih, doğum günü ve gezegen açısı resme girmez. Bağımsız
   inceleme, Güneş'in doğumdaki Güneş'le açı yaptığı günlerde burç ve yorumun birlikte doğum gününü ele verdiğini buldu: o
   günlerde resme burç yazılmaz (`shownSign`). iPhone simülatöründe paylaşım menüsü açıldı; Android'de denenmedi.

41. **Pilo'nun tepkileri (24 Aralık 2026):** `pet`, `dizzy` ve `yawn` pozları, `purr` ve `dizzy` sesleri. Sallamayı iPhone'da
   sistem haber verir (`UIWindow.motionEnded`; simülatörde denendi), Android'de `Shake.kt` ivmeyi yalnızca uygulama açıkken okur; ikisi de `astro/shake`
   kanalından gelir. Eşik (`JOLT`) gerçek Android telefonda ayarlanmalı.

42. **Hava her yerde (24 Aralık 2026):** `Forecast` tahmini saat saat tutar. Bildirim ve ana ekran aracı önceden hazırlandığı için
   uygulama açılınca en çok 60 saatlik hava yazılır, sonrası boş kalır. `umbrella` pozu; araçtaki yağmur `falls` anahtarından
   saat saat çizilir. Bağımsız inceleme, şehir seçmeyene doğum şehrinin havasının adsız söylendiğini ve aracın tahmin bittikten
   sonra da yağmur çizdiğini buldu; düzeltildi, testleri var. Şehir artık yorumdaki "Başka şehirdeyim" ile de değişir. Fırtınada şemsiye açılmaz. Kar taneleri Türkçe harflerin noktasına benzediği için yazının üstüne düşmez.

43. **Geriye dönük denetim ve şehir (25 Aralık 2026):** kullanıcı geçmişe eleştirel bakılmasını ve şehrin elle istenmemesini istedi.
   Konumla bulunan şehir artık `here` anahtarında, yalnızca o telefonda durur ve uygulama açılınca yenilenir (`lookAgain`).
   Kapanan açıklar, hepsinin testi var: başka ülkeye gidince havanın ve şehir düzeltme düğmesinin birlikte kaybolması; ertesi
   günün akşamına yetmeyen hava dosyası (GitHub işi üç saatte bir değil, 5-9 saatte bir çalıştırıyor, dosya bu yüzden 60
   saatlik); ikinci telefonda yarım bırakılan kartın ilk telefondaki yıldızı silmesi; uyku okuması açıkken kayıt yoksa "Nasıl
   uyudun?"un hiç sorulmaması; açık kalan uygulamanın gece yarısını fark etmemesi; doğum bilgisi düzeltilince saklanan öğüdün
   değişmesi; Google bir kez açılamayınca hep açılamaması; yedek kopyalarının geçici klasörde kalması. Silme ve yedek uyarılarına
   mektuplar eklendi (bunun testi yok, yalnızca yazıdır). `stored_names_test.dart` şehir ya da enerji adının değiştirilip eski kullanıcıyı dışarıda bırakmasını önler.
   Ayrı bir ajan bu düzeltmelerde altı kusur buldu, düzeltildi; en önemlisi yeni bağlanan telefonun cevabının yine silinmesiydi.
   Bilerek kalanlar: aynı kişi iki telefonda eşitlenmeden düzenlenirse iki kişi olur; doğum bilgisi düzeltilince eski
   yıldızların "günün konusu" yeni haritaya göre yazılır.

44. **Android'de yeni özellikler (25 Aralık 2026):** PR 37'nin derlemesi emülatörde gezildi: kuruluş, günlük akış, burç oyuncağı,
   gerçek hava dosyası, yorum resmini paylaşma, sallama, okşama, ana ekran aracı (küçük ve ara boy) çalışıyor. Şehir Ankara'dan
   İzmir'e kendiliğinden geçti, araçta yağmur başladı ve şemsiye açıldı. Android yaklaşık konumu on dakika kadar aynı tutar:
   hemen denenirse eski şehir gelir, bu hata değildir. Emülatörde ağ konumu yoktur; `adb shell cmd location providers
   add-test-provider fused` ile verilir. Hava işi `main`'den kendiliğinden çalışıyor.

45. **Dört bölüm (26 Aralık 2026):** kullanıcı alt alta kartları beğenmedi. Eleştiri, sektörle karşılaştırma ve plan
   `docs/tasarim-elestirisi.md`'de. `home_screen.dart` dört bölümü canlı tutar; yalnızca açık olan saatini yeniler ve canlanır.
   Kullanıcının gördüğü "şehir ve mod değişiyor" tutarsızlığı deneme sürümünden değil gerçek hatalardandı: doğum şehrinin
   bulunulan şehir gibi yazılması, Tuzla ve Pendik'in Yalova'ya bağlanması, konum izni kapanınca sessiz kalması, yarım bırakılan
   "Seçimimi değiştir"in saatler sonra yeniden sorması. Düzeltildi. Mod gece yarısı bilerek yeniden sorulur.
   Bağımsız inceleme on bir bulgu verdi; onu düzeltildi, biri yeniden üretilemedi ama testi kondu. En önemlisi, Gökyüzü açılınca
   bir yıllık olay hesabının ekranı dondurmasıydı: orada artık 45 gün bakılır, takvim ekranı bir yılı hesaplar.
   Bilerek kalanlar: listeden seçilen şehir iki telefonda eşitlenir; ana ekran aracı ilk açılışta kısa süre havasız kalabilir.

46. **Zaman çarkı (26 Aralık 2026):** `lib/src/features/time/`. Kullanıcı sordu: "insan bunu yapay zekâya da sorabilir, neden bize
   gelsin?" Cevap: metin kopyalanır, elle keşif ve yıllarca biriken kişisel iz kopyalanmaz. Tarihler `LifeSky.datesOf` ile telefonda
   bulunur. Uranüs, Neptün ve Plüton ilk kez burada kullanılır. Simülatörde görülen hata: çark parmaktan beş kat hızlı dönüyordu; testi var.
   Sekiz gezegen oyuncağı `tool/art/planets.py` ile üretilir.
   Bağımsız inceleme tarihleri PyEphem'le karşılaştırdı: 33.957 tarihte geçiş sayısı hep aynı, %98,4'ü aynı gün, gerisi bir gün
   (biri iki gün) farklı. On dört kusur buldu, hepsi düzeltildi. En önemlileri: doğum saati silinince sayfanın çökmesi, gezegene
   yalnızca dokunmanın zamanı oynatması, yeni izin eşitlenmemesi, bildirime dokununca yarım yazının kaybolması. Geri dönen iz
   bildirimi yalnızca yavaş gezegenlerde gelir, yoksa burç yorumunun bildirimini sık sık bastırırdı.

47. **Astroloji derinleşti (26 Aralık 2026):** kullanıcı sordu: "Astroloji tarafı yeterli mi, gelecek göstermek doğru mu?" Cevap ve
   sıra `docs/astroloji-elestirisi.md`'de: gezegen yerleri hesaptır, anlamı gelenektir, başa ne geleceğini kimse bilemez; bu artık
   uygulamada da yazar ("Nereden biliyoruz?"). Yazılanlar: tam doğum haritası (`stars/birth_chart*.dart`), Ay takvimi (`moon/`),
   kişiye özel yıl (`year/`, ayrı iş parçacığında hesaplanır), İkiniz'de iki haritanın gerçek açıları (`two/between.dart`), yorumda
   Venüs ve Mars retrosu. Bağımsız inceleme ev, açı, evre, burç geçişi ve boşluktaki Ay hesabını PyEphem'le doğru buldu. En önemli
   kusurlar ekranlar arası çelişkiydi, düzeltildi: Ay takviminin şehirden görünmeyen tutulmayı açıklamasız yazması, gece yarısından
   sonraki dolunayın iki ekranda iki ayrı günde durması, kalabalık haritada gezegenin yanlış burcun altında çizilmesi.
   İkinci inceleme, yıl sayfasında hızlı çift dokunuşta çökmeyi ve ev geçişlerinin bir gün geç yazılmasını buldu; düzeltildi, testleri var.
   Haritadan "üçlüm" resmi paylaşılır (`three_card.dart`).
   İlk ekran artık burçtan söz eder; saatsiz doğana Ay burcu tahmin edilmez, olası iki burç yazılır. "Aşk", "iş" ve "enerji"
   sözleri 112 güne kadar aynı kalıyordu; Ay'ın evine göre her gün değişen sözler eklendi (`stars/today_texts.dart`).
   Yeni ekranlar Android emülatöründe gezildi, yıl resmi paylaşıldı.
   "Yükselenini ara" (`chart/rise.dart`, `stars/rise_screen.dart`): saatini bilmeyen kişi o gün hangi burcun ne zaman yükseldiğini
   kaydırarak görür; saat tahmin edilmez.
   Günün burç bilmecesi (`stars/riddle.dart`): var olan burç sözlerinden 36 soru, sırayla döner.
   Ay düğümleri (`stars/nodes.dart`): burç, ev ve dönüş tarihi gerçek düğümden hesaplanır. Ortalama düğümle
   hesaplanan ilk sürümde ay çoğu kişide bir iki ay kayıyordu; ikinci inceleme buldu. Aynı inceleme, yorgun günün kartıyla çelişen günlük sözleri
   ve Ay'ın her turunda (27 gün) aynı sözün gelmesini de buldu; düzeltildi.
   Bağımsız inceleme yükselen saatlerini PyEphem'le 970 anda doğru buldu; on bir kusur düzeltildi. En önemlileri: 1970'ten önce doğana
   öğlen gece çizilmesi (`SkyNow._day` eksi sayıyı yanlış yuvarlıyordu), saatlerin ileri alındığı gün burçların iki kez yazılması,
   "Gece" seçilince 21-24 arasının elenmesi. Günlük sözler 108 oldu, enerji sözleri her enerjiye uyar.
   "Yorumum" sadeleşti: tek kırmızı düğme "Yorumumu paylaş" ve yorumun hemen altında; hangi açı olduğu hep yazar, ona dokununca çark da anlatılır.
   Kart cevaplanınca yarının gerçek açısı söylenir (`Reading.onTheEve`): yarın dönmek için dürüst bir neden.
   Bilerek kalan: bir günde iki boşluk varsa yalnızca ilki yazar (üç yılda iki gün).

48. **Ay ve enerjin (26 Aralık 2026):** `month/moon_and_you.dart`. Kopyalanamayan şey kişinin kendi kaydıdır: Ay'ın elementi ile seçtiği enerji
   yan yana konur. İlk eşik bir kez bakınca iyiydi, ama her gün bakan rastgele kullanıcıların
   beşte biri bir yıl içinde yanlış bağ görüyordu; bağımsız inceleme buldu. Yeni eşik bir yıl her gün bakılarak sınanır. Bilinen sınır:
   28 günlük kendi ritmi olan biri Ay'la bağ görebilir, metin bunu söyler. Yıl sonu özeti elendi: ilk
   kullanıcıların elinde birkaç günlük kayıt olur, gelecek aralıkta yeniden düşünülmeli.

49. **Harita tablosu (26 Aralık 2026):** `stars/chart_table.dart`. Pazar araştırmasındaki "Türkçe ve derin araç" isteği. Ev sistemi seçtirmek
   elendi: aynı kişinin yorumu, kartı ve haritası ayrı evler söylerdi. Şiron paketten gelir, 2018'de Koç'a girdiği günle sınandı.

50. **Bu ne demek? (26 Aralık 2026):** kullanıcı harita tablosuna bakıp "ne olduğunu anlamıyorum" dedi. Meraklı için yazılan ekran, meraklı
   olmayanı dışarıda bırakıyordu. On dokuz terim ve tablonun her satırı artık dokununca açıklanır.
   Bağımsız inceleme tablonun sayılarını 1200 doğumda doğru buldu. Düzelttirdiği en önemli kusurlar: açık kalan pencerenin ertesi günün
   kartını örtmesi ve doğum saati olmayana evlerin saatten hesaplanmış gibi anlatılması.
   Aynı gün yeni ekranlar Android emülatöründe gezildi: harita tablosu, sözlük, açıklamalar, Ay takvimi, yıl, Zaman ve Yükselenini ara
   çalışıyor. Bulunan kusur: büyük yazıda Burcum'un bölüm adları ayrı ayrı boylarda görünüyordu; düzeltildi, testi var.

51. **Telefon denemesi (27 Aralık 2026):** kullanıcı uygulamayı ilk kez kendi iPhone'unda denedi, yirmi dört geri bildirim verdi;
   hepsi `docs/istekler.md`'de. En önemlisi Pilo'nun bulanık ve takılan hareketiydi. Eski dosyalar küçük ve saniyede az kareydi. Şimdi oyuncaklar
   yüksek çözünürlükte birkaç anahtar kare ve bir hareket haritası olarak saklanır; aradaki her kareyi ekran kartı hesaplar
   (`shaders/film.frag`, `ui/film.dart`, `tool/art/film.py`). Boncuk ve inci hızlı döndüğü için ayrı çizilir.
   Gökyüzüne tut baştan yazıldı: yön yazısı, yere bakınca büyük ok, isteğe bağlı kamera (`camera` paketi, görüntü kaydedilmez), burçların
   yolu, 896 sönük yıldız ve ufkun altı. Paylaşılan resimler posta pulu oldu (`sky/stamp.dart`).
   Sabah boncuğunu artık moral belirler.
   Bağımsız inceleme on beş kusur buldu, on dördü düzeltildi. En önemlileri: aynı anda iki kez açılabilen kamera, şehir değişince
   eski şehre göre çalan gökyüzü haberi ve hatırlatma kapatılınca Ay'a mektubun da susması. Bilerek kalan: uyku sorusu
   çıktıktan sonra moral cevabı değişmez, boncuk elle düzeltilir.

52. **Düğmeli bildirim (27 Aralık 2026):** saat planının ilk adımı (`core/bell_pick.dart`). Düğmeye basınca uygulama açılmaz, ayrı bir arka plan
   parçası çalışır; seçimi günlere değil ayrı bir yere (`core/picks.dart`) gün gün yazar, uygulama açılınca kendisi alır. Böylece ikisi birbirinin kaydını ezemez.
   Simülatör, testlerin göremediği bir hatayı gösterdi: açılıştaki temizlik (`sweep.dart`) geçici klasördeki bütün `.json` dosyalarını siliyordu,
   Flutter'ın düğmeler için sakladığı `flutter_callback_cache.json` da gidiyordu ve kapalı uygulamada seçim kayboluyordu. Testi var.
   Ayrı bir ajan eski özelliklere geriye dönük baktı, çökme bulmadı. Düzeltilenler: üst üste iki gün yalnız bildirimden seçince ilk günün
   kaybolması, okunan kartın geç gelen seçimle değişmesi, uzak şehre gidip dönünce "Haber ver" denen olayların silinmesi, hep bildirimden
   seçen Android kullanıcısının iki hafta sonra susması. Düğmeler, öğüt ve yeni plan iPhone simülatöründe ve Android emülatöründe, uygulama kapalıyken denendi. Bilerek kalanlar: bildirimden seçilip cevaplanmayan gün
   hafta sayısına girer ama yıldız olmaz; iPhone yer açmak için Flutter'ın önbelleğini silerse bir sonraki açılışa kadar düğme çalışmaz.
   Aynı gün rakiplerle kıyaslama yapıldı: `docs/rakip-analizi.md`. Oradan çıkan sıra aşağıda.

53. **Otuz gün okuması (27 Aralık 2026):** bir kişinin otuz günlük yorumu art arda okundu. Ay sözü burç başına tekti, iki üç gün aynı kalıyordu; başlıklar da
   sık dönüyordu. 36 Ay sözü, 24 başlık ve 12 sakin gün yazıldı. 60 rastgele kişide otuz günde farklı Ay sözü 12'den 28'e, farklı başlık (orta değer)
   25'ten 27'ye çıktı. Hiçbir gün bir öncekinin sözünü söylemez, testi var. Sözler bağımsız bir okurla denenmedi.

54. **Önündeki yedi gün (28 Aralık 2026):** `stars/week.dart`. Rakip kıyaslamasındaki en büyük ücretsiz eksik. Yeni hesap yok: her günün `Reading`'i
   önceden sorulur, bu yüzden sabah söylenenle hep aynıdır (testi var). Bağımsız inceleme on kusur buldu, düzeltildi.
   En önemlisi: öneri haftanın başladığı güne bağlıydı, aynı günün önerisi ertesi sabah değişiyor ve bazen başka bir evin sözü çıkıyordu. Artık yalnızca o
   güne bağlıdır. Dolunay ve tutulma sözleri Ay takvimiyle aynıdır.

55. **Önündeki otuz gün (28 Aralık 2026):** `lib/src/features/ahead/`. Abonelik adayı. Ev geçişleri ve retrolar yıl sayfasıyla (`staysBetween`, `retrosBetween`),
   günler haftayla (`DayAhead`) aynı koddan gelir, bu yüzden ekranlar çelişmez. Ödeme yok; ne zaman paralı olacağı denemeden sonra kararlaştırılır.
   Bağımsız inceleme on bir kusur buldu, dokuzu düzeltildi. En önemlisi: beş dokunuş sınırı bazen kişinin kendi Güneş dönüşünü gizliyordu; dönüşler ve haftanın
   yıldızlı günü artık hep görünür. Aynı düzeltmeyle yıl sayfası da yılın ilk ve son gününde olan geçişleri kaçırmıyor. Bilerek kalan: 320 genişlikte takvim
   kutuları 38 nokta kalır, yedi sütun oraya 44'lük sığmaz; sayfa açıkken gece yarısı geçerse yeniden açılana kadar eski gün durur.

56. **Saat paketi (28 Aralık 2026):** saat planının ikinci adımı, `core/wrist.dart` ve `AppDelegate.swift` içindeki `Wrist`. Saatten gelen cevap telefonda
   sıraya yazılır, uygulama açılınca alınır; işlenmeden silinmez. Saat uygulaması henüz yok, bu yüzden hiçbir şey yollanmıyor.
   Bağımsız inceleme on kusur buldu, yedisi düzeltildi. En önemlileri: öteki telefondan gelen cevabın eski saat yüzünden ezilmesi ve batıya uçanın
   cevabının "gelecek gün" sayılıp atılması. Kalan iki sınır `docs/saat-plani.md`'de.

57. **Apple Watch uygulaması (28 Aralık 2026):** saat planının üçüncü adımı, `ios/PiloWatch/` ve kadran için `ios/PiloFace/`. Çember saatin kenarındadır,
   tekerlekle ya da dokunarak çevrilir; kart, öğüt, cevap ve damga saatte. Hesap yoktur, telefonun paketi gösterilir. Gerçek saatte denenmedi.
   Bağımsız inceleme on iki bulgu verdi, on biri düzeltildi. En önemlileri: Pilo'nun hareketleri açılırken ekranın donabilmesi, telefonda cevaplanan günün saatte
   yeniden açılabilmesi ve Pilo'ya dokunmanın seçim sayılması. Bilerek kalan: açılışta boş gelen paket silme sayılmaz, çünkü henüz hiçbir şey gelmemiş
   olabilir; denenince saklı kartı sildi. Bu ekran davranışlarının testi yok, simülatörde elle bakıldı; hafıza kuralları CI'da sınanır.

## Araştırmadan kalanlar
- "Beyaz yakalıların çoğu astrolojiye inanıyor" doğrulanmadı. Türkiye için
  güvenilir oran bulunamadı. ABD'de (Pew) inanç yüksek gelirlilerde %16, düşük
  gelirlilerde %37; en güçlü grup 18-49 yaş kadınlar, %43. Hedef bu yüzden 25-40
  yaş, çalışan, çoğu kadın kullanıcı.
- Doğum haritasını saat verisiyle birleştiren başka uygulama bulunamadı. Fark bu.
- Apple falı doymuş kategori sayıyor (4.3(b)). Uygulama "burç" değil, astroloji
  diliyle konuşan günlük enerji arkadaşı olarak tanıtılacak.
- Apple sağlık verisini reklamda kullandırmıyor (5.1.3). Gelir bu yüzden abonelik.
- Yıllık abonelerin yaklaşık %72'si ilk yıl iptal ediyor (RevenueCat 2026). Asıl
  iş satmak değil, her gün açtırmak.
- Paylaşım kartı abonelikten önce gelmeli: kullanıcı getiren o. Uyku bilgisi
  paylaşıma varsayılan olarak girmez.
- Fiyat ve ücretli özellik ayrıntısı henüz kararlaştırılmadı.

## Bilinen durum
- 659 test geçiyor. Kart resimlerini görmek için: `SHARE_OUT=klasör flutter test test/share_test.dart`.
- Arayüz iPhone 17 simülatöründe gezildi, 27 Aralık'ta kullanıcı iPhone'unda denedi. O günkü düzeltmeler **gerçek telefonda
  denenmedi**; animasyon akıcılığına orada bakılmalı. VoiceOver'ın
  okuduğu etiketlere bakıldı, sesli denenmedi. "Hareketi azalt" simülatörde açılmadı.
- 320 genişlikte ekranda (iPhone SE 1) biraz büyütülmüş yazı kelimeleri bölebilir.
- Görseller yaklaşık 56 MB (yüksek çözünürlük ve hareket haritaları). Pilo dosyalarını küçültmek için saydamlık kalitesini
  düşürmek gölgeyi halkalı yapıyor; denendi, vazgeçildi.
- `.github/workflows/test.yml` her PR'da çalışıyor.
- Android bu bilgisayarda derlenemiyor (Java yok); CI her PR'da derler. Emülatörde
  gezildi, gerçek telefonda denenmedi.
- Hatırlatma sabit anlara kurulur: başka saat dilimine giden, uygulamayı açana kadar
  eski saatle uyarılır.
- `cfprefsd` yeniden başlatılınca simülatör açık/koyu ayarını uygulamalara iletmiyor;
  bu uygulamanın hatası değil.
- Dart'ta `\b` Türkçe harfleri tanımaz; yasak kelime testi bu yüzden harfleri
  açıkça yazar.
- `timezone` paketinde `latest.dart` bir saat dilimini içermiyor; `latest_all.dart`
  kullanılır.
- `astro_backend` ilk sürümde yok. Dönülürse: bulunamayan eve sessizce "1. ev"
  diyor, kutup bölgelerinde hata veriyor, Swiss Ephemeris'in AGPL/ücretli lisansı
  çözülmeli.

## 3B görselleri yeniden üretmek
Python 3.13 gerekir. Çizimler tek tek yapılır: üçü birden çalışınca bilgisayar belleksiz kalıp yeniden başladı. Bir poz M4 işlemcide yaklaşık iki dakika sürer; hepsi bir saat kadar.

```bash
python3.13 -m venv /tmp/art && /tmp/art/bin/pip install bpy==5.3.1 pillow numpy scipy OpenEXR
/tmp/art/bin/python tool/art/pilo.py assets/art high     # hello, low, mid, high, give, cheer, gaze, party, doze, sleep, pet, dizzy, yawn, umbrella, duo; ya da: all
/tmp/art/bin/python tool/art/props.py assets/art h05     # ya da: all
/tmp/art/bin/python tool/art/signs.py assets/art aries   # ya da: all
/tmp/art/bin/python tool/art/planets.py assets/art saturn   # ya da: all
/tmp/art/bin/python tool/art/tabs.py assets/art   # alt çubuk ve zaman çarkı için küçük, durağan resimler
/tmp/art/bin/python tool/art/icon.py .
```

## Sıradaki işler
Önce `docs/istekler.md`.

Kullanıcı yayından önce işe yarayan ve şaşırtan özellikler istedi (23 Aralık 2026).
Yapıldılar; gerçek telefonda denenmeleri kaldı.

0. **Rakip kıyaslamasından:** otuz günün yorumu okundu ve düzeltildi (53. madde); "Haftan" ve "Ayın" (abonelik
   adayı) yazıldı (54. ve 55. madde). İkiniz'i kare kodla doldurmak doğum bilgisini telefondan çıkarır, önce kullanıcıya sorulur.
   **Zaman çarkı**nın sonrası: paylaşılan resim (dönüş tarihi doğum yılını ele verir, önce bu çözülmeli), yıl sonu özeti. Abonelik adayı derin geçmiştir; kararı deneme verecek.
1. **Gökyüzü anısı** gerçek telefonda, gece gökyüzünde denenmeli; emülatörün kamerasıyla çalıştı.
2. **Ay'a mektup** gerçek bildirimle denenmeli: dolunay sabahı haber geliyor mu?
3. **Eşitleme** (`merge.dart`, `sync.dart`): iPhone simülatöründe gerçek hesapla çalıştı;
   Android'de `deneme-…` derlemesiyle denenmeli. Karar
   `docs/design.md` tablosunda. 50-100 kişilik denemeden önce Google
   projesi yayına alınmalı (gizlilik metninin web adresi gerekir), yoksa herkes elle eklenir. iCloud, Apple geliştirici hesabı açılınca.
4. **Gökyüzüne tut** gerçek telefonda denenmeli: yön doğru mu, pencere titriyor mu?
5. 50-100 kişilik deneme (`docs/deneme.md`), sonra abonelik. Önce gereken:
   Google Play hesabı.
6. Akıllı saat: uykuyu okumak yazıldı, gerçek saatle denenmeli. Yayında Google Play'de sağlık verisi
   beyanı gerekir; ret ilk yayını durdurmasın diye ilk sürüm bu izinsiz çıkabilir. **Saatte Pilo** (ikinci adım) öne alındı: sıradaki iş `docs/saat-plani.md`, 1. adım.
7. Hava dosyasına lansmandan önce yer bulunmalı (örneğin Cloudflare; hesabı kullanıcı açar). Adres uygulamanın içinde yazar
   (`weather.dart`), eski sürümler eski adrese bakmayı sürdürür; 50-100 kişilik denemeye bugünkü adres yeter.
8. Yayın öncesi: avukat görüşü. Tam liste `docs/design.md` sonunda.
