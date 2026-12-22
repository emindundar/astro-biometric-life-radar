# Astro: ürün tasarımı

## Ne ve kimin için
Telefonda her sabah açılan, 20 saniyelik günlük kart. İlk hedef: Türkiye'de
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
| Hesap | Telefonda, `astro_ephemeris` (MIT) | Sunucu yok, veri çıkmaz, internetsiz çalışır | Sunucuda Swiss Ephemeris (AGPL ya da ücretli lisans) |
| Kayıt | Yalnızca telefonda | KVKK yükü en az | Hesap açtırmak |
| Yaş | 16+; Apple Health bağlantısı 18+ | İçerik gençlere uygun, veri telefondan çıkmıyor. Sağlık verisinde yetişkin onayı aranır | 18+ (gereksiz daraltır), 13+ (veli onayı yükü) |
| Platform | Önce iPhone, sonra Android | Apple Watch; tek platformda hızlı öğrenme | İkisi birden |
| Gelir | Abonelik | Sağlık verisi reklamda kullanılamaz | Reklam, jeton |

`astro_ephemeris` yeni ve az kullanılan bir paket. Bu yüzden sürümü sabittir ve
Swiss Ephemeris ile üretilmiş 120 haritaya karşı test edilir.

`astro_backend` ilk sürümde kullanılmaz. Eşitleme gibi sunucu isteyen bir özellik
gelirse geri döneriz.

## Görünüm ve akış
**Pilo**, küçük bir ay, uygulamanın yüzüdür. Belindeki çember enerjisini gösterir:
yorgunken yere düşer, enerjikken hızla döner. Dokununca sevinir, öğüdü kartla uzatır.

- **Tek ekran, tek iş.** Üstte ilerleme, ortada sahne, altta tek kırmızı buton.
  Beyaz buton ikinci seçenektir; öğüt sorusunda iki cevap da
  beyazdır, çünkü yönlendirme cevabı bozar. Buton ne yapacağını yazar.
- **Günlük akış:** seç → tempo → günün konusu → öğüt → özet. Özetten sonra yapılacak
  iş yoktur; uygulama "yarın görüşürüz" der.
- **Varsayılan değer cevap sayılmaz:** tarih ve saat seçilmeden devam edilemez.
- **Dokunulan şey tepki verir.** Enerji, Pilo'nun çemberindeki boncuk kaydırılarak
  seçilir; günün kartı sapan gibi çekilip bırakılır; cevap verilince haftaya damga
  iner. Hepsi düz dokunuşla, VoiceOver ile ve "Hareketi azalt" açıkken de çalışır.
- **Hafta şeridi** gelinen günleri gösterir. Kaçan gün, bozulan seri ya da kayıp yoktur.
- **3B görseller** `tool/art/` içinde Blender ile üretilir (`pilo.py`, `props.py`,
  `pack.py`, `icon.py`) ve hazır animasyon olarak pakete girer. Telefonda 3B motor
  yoktur: hızlı açılır, pil yemez. Hepsi bizim; dışarıdan görsel alınmaz.
- **Kod:** renkler ve ortak parçalar `lib/src/ui/toy.dart` içinde. Yeni ekran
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
- **Bir ay sonra:** Ay başa döner. Metinler tekrar etmeye başlar, bu yüzden
  denemeden önce içerik büyütülmelidir.

## Aşamalar
1. **Günlük kart (bitti):** doğum bilgisi, enerji kartı, günlük kart, geri bildirim.
2. **Apple Health:** uyku otomatik gelir, kullanıcı istemezse kart seçer.
   Sonunda 50-100 kişilik deneme. Soru: 7 gün sonra hâlâ açıyorlar mı?
3. **Paylaşım kartı, hatırlatma ve abonelik.** Deneme iyi giderse. Abonelikte
   geçmiş günlerin özeti olur; yapay zekâ kullanılmaz.
4. **Mağaza ve lansman.** Android ile birlikte.

## Yapmayacaklarımız
Sohbet botu, fal, gelecek tahmini, teşhis, reklam, kullanıcı verisi satışı.

## Yayından önce kullanıcıya düşenler
Apple geliştirici hesabı, uygulama kimliği (`com.example.astro` değişecek),
avukat görüşü (KVKK, 16+ yaş sınırı, 18 yaş altına abonelik, aydınlatma metni, "fal" mevzuatı), fiyat onayı.
