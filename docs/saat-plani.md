# Saatte Pilo: plan

27 Aralık 2026. Kullanıcı istedi: saat işi sonraya kalmasın. Bu dosya kararları ve sırayı tutar. İlk üç adım yazıldı; Apple Watch uygulaması simülatörde çalışıyor, gerçek saatte denenmedi.

## Söz
"Telefonu çıkarmadan, on saniyede: Pilo'nun çemberini çevir, günün öğüdünü al."
Saat küçük telefon değildir. Orada okunmaz, yazılmaz, gezilmez; bakılır, çevrilir, gülümsenir.

## Kararlar
| Soru | Karar | Neden |
|---|---|---|
| Hangi saatler? | Önce Apple Watch, sonra Wear OS (Galaxy Watch 4 ve sonrası, Pixel Watch) | Elde iPhone var, ilk deneme orada yapılır. İki uygulama aynı anda yazılırsa aynı tasarım hatası iki kez düzeltilir |
| Huawei, bileklik ve öteki sistemler? | Uygulama yok, telefonun bildirimi yeter | Her biri ayrı dil, ayrı mağaza. Bildirimdeki düğmelerin orada görüneceği söz verilmez |
| Yalnızca bildirim mi? | Hayır, ama ilk adım odur | Düğmeli bildirim saat uygulaması olmadan da çalışır. Asıl keyif saat uygulamasında |
| Ayrı modül mü? | Evet: küçük, yerli iki uygulama. Hesap telefonda kalır | Flutter Apple Watch'ta çalışmaz. Astroloji hesabı ikinci kez yazılırsa iki ekran iki ayrı şey söyler |
| Yeni depo mu? | Hayır, aynı depo | Aşağıda |

## Neden aynı depo
- Apple Watch uygulaması iPhone uygulamasının **içine** konur ve birlikte imzalanır; Apple ikisini tek projede tutmayı önerir.
- Android'de telefon ve saat ancak aynı uygulama kimliği ve aynı imza anahtarıyla konuşur. İkinci depo, anahtarın ikinci kopyası demektir.
- Telefonun yolladığı paket değişince saat de aynı PR'da değişir, testler ikisini birlikte sınar.
- Bunu bir kez yaşadık: `astro_backend` ayrı depodaydı, uygulamayla arasında hiç bağ kurulmadı.

Ayrı depo, saat uygulaması telefonsuz ve tek başına satılırsa yeniden düşünülür.

## Saatte ne olacak?
**İlk sürüm**
1. **Sabah bildirimi düğmeli olur:** "Düşük", "Orta", "Yüksek". Dokununca seçim kaydedilir, öğüt ikinci bir bildirimle gelir.
   Telefonda da işe yarar. Mektup, iz ve gökyüzü haberlerinde bu düğmeler olmaz.
2. **Bugün:** Pilo ekranın ortasında, çemberi saatin kenarında. Yandaki tekerlek (Digital Crown) boncuğu çevirir, saat tık tık
   titrer, bırakınca Pilo o enerjiye girer. Dokununca kart açılır, öğüt okunur, "Uygun" ya da "Bana göre değil" denir, damga iner.
3. **Saat kadranında Ay:** Ay'ın o günkü gerçek yüzü ve Ay'ın burcu; geniş alanda günün yorumunun başlığı. Kart açılmasa da her gün değişir.

Saatte cevaplanan gün orada değişmez; fikrini değiştiren telefondan değiştirir. Saat uygulaması sesli değildir, yalnızca titrer.

**Saate özgü yeni oyun (ikinci sürüm): Ay'ı çevir.** Tekerleği çevirdikçe günler akar, Ay büyür ve küçülür, burcu değişir; yeni
ay ve dolunayda saat bir kez tıklar. Ay takvimi telefonda da var, ama orada parmakla kaydırılır; saatin tekerleği bu iş için yapılmış gibidir.

**Sonraki adaylar:** Pilo'yu bilekte uyutmak, cepten günün tek işini gösterip "Bitti" demek. Denemede istenirse yapılır.

**Saate gelmeyecekler:** doğum haritası, tablo, uzun yorum, mektup, İkiniz, Zaman çarkı, gökyüzüne tut, paylaşım ve ayarlar (küçük
ekranda eziyet olur); nefes, nabız ve stres (sağlık yorumuna girer). Uyku için saat uygulaması gerekmez: saat onu zaten telefonun sağlık
uygulamasına yazar, Astro oradan okur.

## Kurallar
- Saat kendi başına hiçbir şey hesaplamaz ve uydurmaz. Paketi yoksa ya da bittiyse "Telefonunda Astro'yu aç" der.
- Doğum tarihi, saati, yeri, burç, uyku, cepteki iş ve mektup saate gitmez. Kadranda yalnızca Ay ve yorumun başlığı durur: bileği başkası görebilir.
- Boncuk çevrilmeden seçim sayılmaz, telefondaki gibi.
- Kaçan gün, seri ve "kalk, hareket et" yoktur. Yeni bildirim eklenmez, var olan sabah bildirimi kullanılır.
- Yazı en çok iki kısa parça; "Hareketi azalt", VoiceOver ve TalkBack çalışır. Her şey tekerleksiz, düz dokunuşla da yapılır.
- Saat ücretsizdir: her gün açtıran yüzey odur.

## Nasıl çalışır
- **Telefondan saate:** `lib/src/core/home_widget.dart`'ın bugün hazırladığı on dört günlük paket büyür: her gün için başlık, Ay'ın burcu ve
  yüzü, konu ve üç enerjinin öğüdü. Öğüt yalnızca güne, haritaya ve enerjiye bağlıdır (`DailyCard.forDay`), bu yüzden önceden
  hazırlanabilir ve telefon uzaktayken de saatte kart açılır.
- **Saatten telefona:** gün, enerji, cevap ve cevabın verildiği an. Telefon uzaktaysa sırada bekler, sonra gider.
- **Çakışma:** gün, cevabın geldiği ana göre değil verildiği güne göre yazılır. Cevaplanmış gün yarım karta yenilmez, ikisi de
  cevaplıysa sonraki kazanır; kural `merge.dart`'takiyle aynıdır.
- **Silme:** "Bütün bilgilerimi sil" saate boş paket yollar, saat her şeyi unutur. Eski bir seçim silinen günü geri getiremez.
- **Yerler:** `lib/src/core/wrist.dart` (köprü), `ios/PiloWatch/` (SwiftUI) ve kadran parçası, `android/wear/` (Kotlin).
- **Görseller:** Pilo'nun var olan pozlarından küçük boy kareler. Hedef saat başına en çok 10 MB.

- **Sahip kodu:** pakette rastgele bir kod durur, saatten gelen cevap onu geri getirir. "Bütün bilgilerimi sil" kodu da siler; eski kodla
  gelen cevap yazılmaz. Paket yalnızca saatte Astro kuruluysa hazırlanır.
- **Cevap saati:** telefonda bir günün ne zaman seçildiği yalnızca o telefonda, son on dört gün için tutulur (`touched`); yedek dosyasına ve Drive'a girmez,
  telefonun kendi yedeğinde bulunabilir. Drive'dan ya da yedekten değişen günün saati silinir: bilinmeyen saat, telefondaki cevabı korur.
- **Bilinen sınırlar:** pakette burç yazmaz, ama Ay'ın burcu ile konuyu yan yana koyan uzman bir göz Güneş burcunu ya da yükseleni çıkarabilir.
  Uzun süre bekleyen saat cevabı, henüz eşitlenmemiş ikinci telefondaki daha yeni cevabı geçebilir.

## Bilinen tuzaklar
- iPhone'dan yollanan yeni bilgi, saat uygulaması açılmadan kadrana her zaman yansımıyor; Apple bu hatayı doğruladı. On dört günlük
  paket bu yüzden önden gider ve kadran günü kendi çevirir. Yalnızca "bugün seçtiğin enerji" geç görünebilir, o yüzden kadrana konmaz.
- Bildirim düğmesi uygulama kapalıyken çalışır. Seçimi yazan arka plan ile açık uygulama birbirinin üstüne yazmamalı: önce bunun testi yazılır.
- Wear OS'te saat Bluetooth'tan uzaktaysa Google paketi kendi sunucusundan, uçtan uca şifreli geçirir. Bu, "verin telefondan çıkmaz"
  sözüne istisnadır: Android adımından önce kullanıcıya sorulur ve gizlilik metnine yazılır. Apple Watch adımında da "saatine gider" cümlesi eklenir.
- iPhone'a bağlı bir Wear OS saatle bu yol çalışmaz; o kişi yalnızca bildirimi görür.
- Ücretsiz Apple hesabı uygulama grubunu imzalamıyor (ana ekran aracında görüldü). Kadran parçası gerçek saatte, ücretli hesap
  açılana kadar denenemeyebilir; simülatörde denenir.
- watchOS 27.3 simülatörü kurulu. Uçtan uca denemek için aynı kuşaktan iOS simülatörü ya da gerçek saat gerekir. Android saati yalnızca CI derleyebilir (Java yok).
- Gerçek saate ilk deneme (28-29 Aralık 2026): iPhone sürümü kuruldu, saat Mac'te görünmedi. Neden sistem kaydında yazıyor: Xcode 27, bu iPhone'a bağlı
  saati kablo üzerinden kendiliğinden eşleştirmiyor ("Skipping companion proxy bootstrap pairing"). Eşleştirme elle başlar: Device Hub, +, Pair Nearby Device,
  Apple Watch; sonra saatte Geliştirici Modu. İmza bugün yalnızca telefonu kapsar, saat görününce yeniden imzalanmalı.
- Xcode, yeni bağlanan telefonun dosyalarını kopyalarken bir ara 12 GB'ı geçer, sonunda 6,5 GB kalır: önce diskte yer açılmalı.
- watchOS WebP okumaz: Pilo'nun saatteki hareketleri HEIC dizisidir (`tool/art/watch.py`).
- Saat uygulaması varken iPhone derlemesi simülatörde cihaz ister: `flutter build ios --simulator -d <cihaz>`.
- Saatin hafıza kuralları tek komutla sınanır: `swiftc ios/PiloWatch/Memory.swift tool/watch_check.swift -o /tmp/saat && /tmp/saat`.
- Google Play saat uygulamasını ayrı dosya olarak ister ve ayrıca inceler; sürüm numarası telefonunkiyle çakışmamalı.

## Sıra
| Adım | İş | Bitti sayılır |
|---|---|---|
| 1 (yazıldı) | Düğmeli sabah bildirimi, iki platform. Gerçek telefonda ve saatte denenmedi | Uygulama kapalıyken seçim kaydolur, öğüt gelir, açık uygulamayla çakışmaz |
| 2 (yazıldı) | Paket ve köprü (`wrist.dart`), testleri. iPhone tarafı derlendi, karşısında saat uygulaması olmadığı için gerçek alışveriş denenmedi | On dört gün, üç enerji; çakışma, silme ve eski gün testleri geçer |
| 3 (yazıldı) | Apple Watch: Bugün ve kadranda Ay. iPhone 26.5 ile saat 27.3 simülatörü tam eşleşmediği için iki yön ayrı ayrı sınandı: gerçek paket saate, gerçek cevap telefona elle kondu. Kadran parçası kadranda görülmedi | Saat simülatöründe akış baştan sona, telefon uzaktayken de |
| 4 | Gerçek Apple Watch'ta deneme | Titreşim, okunurluk, pil |
| 5 | Wear OS: aynı iki parça | Emülatörde akış, CI derlemesi |
| 6 | Ay'ı çevir, iki saatte | Ay'ın yüzü telefondakiyle aynı günde aynı |

Her adım ayrı PR'dır ve sonunda eski özelliklere dönük uyum testi yapılır. 1. adım saati olmayana da yarar. 4. adımda saatte kart
açmak telefondan daha keyifli çıkmazsa Wear OS'e geçilmez, önce tasarım değişir.

## Kaynaklar
- [Apple: var olan iPhone uygulamasına saat eklemek](https://developer.apple.com/documentation/watchos-apps/setting-up-a-watchos-project)
- [Apple: tek projede tutma önerisi](https://developer.apple.com/forums/thread/657869)
- [Apple: bildirim telefona mı saate mi düşer](https://developer.apple.com/documentation/watchos-apps/taking-advantage-of-notification-forwarding)
- [Apple: kadranın yenilenmeme hatası](https://developer.apple.com/forums/thread/789024)
- [Google: saat ve telefonun konuşması](https://developer.android.com/training/wearables/data-layer/accessing)
- [Google: saat uygulamasını yayınlamak](https://developer.android.com/distribute/googleplay/wear)
