# Astro: ürün tasarımı

## Ne ve kimin için
Telefonda her sabah açılan, 20 saniyelik günlük kart. İlk hedef: Türkiye'de
25-40 yaş, çalışan, çoğu kadın kullanıcı. Amaç: abonelikle gelir.

**Ana kural: beden karar verir, gökyüzü anlatır.** Enerji başlığı ve öğüdü seçer;
Ay'ın kullanıcının haritasında bulunduğu ev konuyu seçer.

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
