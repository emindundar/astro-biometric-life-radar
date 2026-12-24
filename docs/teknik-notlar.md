# Teknik notlar

Kodda yorum satırı yoktur. Kodun kendisinin anlatamadığı nedenler burada durur.
Bir satır sana gereksiz ya da yanlış görünürse silmeden önce buraya bak.

## Kart ve metin
- Kart yerel öğlene göre hesaplanır, böylece gün boyu aynı kalır.
- Ay bir eve 27-28 günde döner. Günler altı öğüt üzerinden sayılınca öğüdün çoğu iki ay
  sonra geri gelir (`daily_card.dart`).
- Metin tablolarının sırası anlamlıdır: `[ev - 1][enerji][seçenek]`. İkiniz tabloları ateş,
  toprak, hava, su sırasındadır: ateş-ateş, ateş-toprak, ... (`two_texts.dart`).
- Doğum saati bilinmiyorsa evler Güneş burcundan sayılır, gökyüzü hesabında öğle alınır.
- "Uygun" denen öğüt kelimesi kelimesine saklanır: metinler ve doğum bilgisi değişebilir.
- İkiniz'de fazladan adım, sırayla gösterilen üç kişinin hep aynı öneriyi görmesini önler.
- En çok seçilen haftanın günü kendi içindeki orana göre bulunur; yoksa uygulamanın en çok
  açıldığı gün hep kazanırdı.

## Gökyüzü
- `star_data.dart` dosyasını `tool/sky_data.py` yazar: ad, sağ açıklık, dik açıklık (derece, 2027),
  parlaklık (küçük olan parlak). Pusula sapmaları World Magnetic Model 2025'ten, 2027 için.
- Gün doğumu Güneş'in üst kenarına göredir ve hava kırılması eklenir: 0,833 derece.
- Dünya 25-65 mikrotesla çeker; dışına çıkan değer yakındaki bir mıknatıstır.
- Pusula verisi: önce yukarı yön x, y, z, sonra mıknatıs x, y, z, sonra güven (0 yok, 1 az, 2 iyi).
- Gündüz Güneş'e yakın hiçbir şey aranmaz: kimse Güneş'e bakmasın.
- "İyi geceler" selam değil vedadır, bu yüzden kullanılmaz.

## Ekran
- Zemin renkleri OKLCH ile seçildi: gündüz 0,87/0,06, gece 0,29/0,06. Yalnızca ton değişir.
- Konuşma balonundaki bütün sözler yer kaplar, biri görünür: çember parmağın altından kaymaz.
- Hikâye uygulamaları resmin üstündeki ve altındaki 250 noktayı kendi düğmeleriyle örter.
- Paylaşılan resimde yıldızlar tek renktir, çünkü renk enerjiyi ele verir.
- Yan yana üç söz ve yedi harflik hafta satırı büyüyemez; oralarda yazı büyütme sınırlıdır.
- `liveRegion` ve `container` anlam etiketleri VoiceOver içindir, süs değildir.

## iPhone ve Android
- Android sürüm güncellemesini ancak aynı anahtarla imzalanmışsa kabul eder; sürüm numarası
  her derlemede büyümelidir.
- Android aracı gece yarısı on dakikalık pencereyle yenilenir: kesin saat izni olmadan en kısası budur.
- Android uygulamadan çıkılınca algılayıcıları kendisi durdurmaz; `Compass` durdurur.
- Android'de ağırlık algılayıcısı durunca yukarıyı gösterir, iPhone'da aşağıyı.
- `raw/keep.xml` küçültücünün bildirim simgesini silmesini önler: adı yalnızca Dart'ta geçer.
- `backup.xml` Android 9 öncesinde bilerek var olmayan bir dosyayı gösterir: orada yedek
  şifrelenmediği için hiçbir şey kopyalanmaz.
- `widget_colors.xml` ve `PiloWidget.swift` renkleri `mood.dart` ile aynı olmalıdır.
- iPhone konum yöneticisi izin sorulmadan önce de bir kez haber verir; bu yok sayılır.
- iPhone aracında renkli ana ekran Pilo'yu tek beyaz lekeye çevirirdi; tam renkli çizilir.
- Apple saydam simgeyi reddeder (`icon.py`).
- Render zemininde 7/255'e kadar bir sis kalır ve soluk kutu gibi görünür; `pack.py` temizler.
- `compileSdk = 37`: `flutter_local_notifications` ister.
- `props.py` içindeki h01-h12 on iki evdir: ayna, taş, mektup, ev, rüzgârgülü, liste, iki kalp,
  anahtar, balon, bayrak, üç ay, bulutta ay.

## Kayıt ve eşitleme
- Hatırlatmalar iki haftalık kurulur: bırakan kullanıcı sonsuza kadar çağrılmaz. Yoldaki mektubun günü
  ne kadar uzakta olursa olsun ayrıca kurulur, doğum günü sözünün de önüne geçer. Kapatınca da
  plan yeniden yazılır, çünkü iptal başarısız olmuş olabilir. Planlar sıraya girer, karışmaz.
- Yedek yazılırken bütün anahtarlar aynı anda yazılır; arada verilen cevap kaybolmaz.
- Eşitlemede bir iş kendi yazısının özetiyle adlandırılır: silinen işin yazısı bulutta kalmaz.
- Saat geri alınsa bile yeni değişiklik eskisinden büyük zaman alır.
- Dolu Drive yazmayı reddeder ama silmeye izin verir: "Bütün bilgilerimi sil" o zaman dosyayı
  kaldırır. Öteki telefon kendi kopyasını bulamayınca durur, geri yazmaz.
- Bulutta iki dosya oluşursa önce ilki yazılır, öteki ancak ondan sonra silinir.
- Buluttaki kopya `version: 2` yazılır, 1 ve 2 okunur: mektubu tanımayan eski sürüm onu silindi sanıp
  buluttan kaldırırdı, artık okuyamaz ve durur. Tanınmayan bir liste hiç silinmiş sayılmaz. Yeni liste
  ekleyince sürümü artırmak gerekmez.
- Bir telefonda silinen okunmamış mektup ötekinde açılırsa okunmuş olarak kalır: kaybolmasından iyidir.
- Yeni sürümün yazdığı ya da bozuk dosyanın üstüne hiç yazılmaz.
- `disconnect()` kullanılmaz: kullanıcının öteki telefonlarının iznini de kaldırırdı.
- `GIDClientID` ve ters yazılmış hâli `Info.plist` içindedir; ikisi uymazsa giriş uygulamaya dönmez.

## Saatten uyku
- Paket kullanılmadı: iPhone'da HealthKit, Android'de sistemin kendi Health Connect'i (Android 14 ve sonrası) okunur.
  Daha eski Android'de anahtar görünmez.
- iPhone, okuma izninin reddedildiğini uygulamaya söylemez; yalnızca boş liste döner. Bu yüzden "izin yok" değil
  "kayıt göremiyorum" denir.
- Saat ve telefon aynı uykuyu yazabilir: üst üste gelen süreler bir kez sayılır. 90 dakikadan uzun ara yeni uykudur.
- Android'de `PrivacyActivity` olmadan sistem sağlık iznini sormadan reddeder.

## Ses
- Paket yok. iPhone'da `AVAudioPlayer` ve `.ambient`, Android'de `SoundPool` ve `ASSISTANCE_SONIFICATION` kullanılır:
  ikisi de telefonun sessiz ayarına uyar ve müziği kesmez. `AudioServices` kullanılmaz: kulaklık takılıyken bile
  hoparlörden çalar.
- Yeniden üretmek için: `/tmp/art/bin/pip install numpy && /tmp/art/bin/python tool/art/sounds.py`.

## Test
- Dart'ta `\b` yalnızca ASCII harfleri tanır; yasak kelime testi harfleri açıkça yazar.
  Teste takılan metin yeniden yazılır, liste kısaltılmaz.
- 120 doğum haritası swisseph 0.5.17 ile, gök konumları PyEphem ile üretildi.
- `SHARE_OUT=klasör flutter test test/share_test.dart` paylaşım resimlerini dosyaya yazar.
- Test yazı tipi gerçeğinden çok daha geniştir; son test gerçek yazı tiplerini yükler, sonda kalmalıdır.
