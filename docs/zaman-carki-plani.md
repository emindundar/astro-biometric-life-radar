# Zaman çarkı ve gökyüzü izi: plan

26 Aralık 2026. Neden: `docs/pazar-arastirmasi.md`. Kullanıcı planı Claude'a bıraktı.

## Söz
"Gezegeni tut, zamanı çevir. Haritana ne zaman dokunduğunu kendi elinle bul."
Sohbet botu bir cevap yazar; burada insan arar, bulur, işaretler ve yıllar sonra yeniden karşılaşır.

## Kullanıcı ne yapar?
1. **Burcum > Zaman** açılır: ortada kendi haritası, çevrede bugünün gezegenleri.
2. **Bir gezegen seçer ve parmağıyla çevirir.** Ay'ı tutunca günler, Güneş'i tutunca aylar, Jüpiter'i
   tutunca yıllar akar. Bir açı tam olunca telefon tık eder, çizgi yanar.
3. **Altta o günün dokunuşları** yazar: hangi gezegen, haritadaki neye, kaç derece uzakta.
4. Bir dokunuşa basınca **hayatındaki bütün tarihleri** gelir: "Üçüncü kez". Tarihe basınca çark oraya uçar.
5. **İz bırakır:** o güne kısa bir ad verir ("Yeni eve taşındım"). İzler listelenir; aynı dokunuş yeniden
   gelince "O gün bunu yazmıştın" denir.

## Sınırlar
- Gelecek tarih gösterilir, ama ne olacağı söylenmez. Söz açının neyi *anlattığıdır*, ne getireceği değil.
- İyi gün, kötü gün, puan ve renk yargısı yok.
- İz metni yorumlanmaz, kelimesi kelimesine geri verilir; bildirime ve araca yazılmaz.
- Doğum saati yoksa Ay ve yükselen yok; yavaş gezegenlerin günü bilinemediği için onlar da yok, nedeni yazar.
- İnternet, hesap ve yapay zekâ gerekmez.

## Parçalar
| Dosya | İş |
|---|---|
| `time/touch.dart` | Dokunuş hesabı: o günkü dokunuşlar ve bir dokunuşun bütün tarihleri |
| `time/touch_texts.dart` | Gezegen ve nokta sözleri |
| `time/traces.dart` | İzlerin saklanması; yedek, eşitleme ve silme ile |
| `time/time_wheel.dart` | Çevrilen çark |
| `time/time_view.dart` | Bölüm sayfası |
| `tool/art/planets.py` | Sekiz gezegen oyuncağı |

## Sıra
Önce hesap ve testleri (yayımlanmış Satürn ve Jüpiter dönüşleriyle karşılaştırma), sonra saklama ve
eski özelliklerle uyumu, sonra çark, en son bildirim. Her parçadan sonra testler.

## Sonraya kalanlar
Paylaşım resmi (dönüş tarihi doğum yılını ele verir, ayrı düşünülmeli), Usta görünümü (ev sistemi, açı
payı ayarı), yıl sonu özeti, ay düğümleri ve Kiron.
