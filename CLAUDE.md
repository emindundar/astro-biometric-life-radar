# Astro

Türkçe günlük kart uygulaması (Flutter). Hedef: mağazaya çıkmak ve abonelikle
para kazanmak. Metin değiştirmeden önce `docs/content-rules.md` oku.

Ürün, görünüm ve aşamalar: @docs/design.md

Kullanıcının istekleri ve durumları: @docs/istekler.md

Geçmiş, nedenler ve sıradaki işler: @docs/history.md

## Kurallar
- Beden karar verir, gökyüzü anlatır. Sohbet botu ve canlı metin üretimi yok.
- Kullanıcı verisi telefondan çıkmaz. Ağ isteği, analiz ya da reklam paketi
  eklemek tasarım değişikliğidir: önce `docs/design.md` güncellenir ve sorulur.
- Hata gizlenmez: hesaplanamayan ya da seçilmeyen şey için uydurma değer dönülmez.
- Önce başarısız test, sonra kod. Bulunan her hata için bir test kalır.
- Kodda yorum ya da açıklama satırı olmaz (kullanıcının kuralı). Neden, isimle ve testle
  anlatılır; gerekirse `docs/teknik-notlar.md`'ye yazılır. Yalnızca aracın okuduğu satırlar
  (`// ignore:`, `#!`) kalabilir.
- Ürün ve teknik kararları kendin ver, en düşük riskli olanı seç. Şunlar için sor:
  ödeme, mağaza hesabı, yayın, `main`'e birleştirme.
- Kullanıcıya Türkçe, kısa ve sade yaz. Katılmadığın yeri açıkça söyle.
- Depo herkese açık: kişisel bilgi, anahtar ve konuşma dökümü koyma.

## Çalışma düzeni
- `main` yayındaki sürüm, `develop` geliştirme dalıdır. Her iş `develop`'tan açılan
  `feature/...` dalında yapılır, PR ile ve CI yeşilken `develop`'a girer.
- İş bitince commit ve push sorulmadan yapılır; GitHub her zaman günceldir.
- Kullanıcının söylediği her fikir aynı gün `docs/istekler.md`'ye yazılır, durumu güncel tutulur.
- Kullanıcı az yönlendirir: sıradaki işi `docs/history.md` listesinden kendin al,
  eksik gördüğünü listeye ekle. Mühendis, tasarımcı ve pazarlamacı gibi düşün:
  "kullanıcı yarın neden yeniden açar?"
- Kurulu skill'ler izin istenmeden kullanılır. Ana akış `superpowers`, sade kod
  `ponytail`, ekran `frontend-design` ve `impeccable`, güvenlik `security-audit`,
  fiyat ve lansman `pricing` ve `launch`.

## Bitti demeden önce
```bash
dart format lib test && flutter analyze && flutter test
```
Ekran değiştiyse uygulamayı çalıştır ve ekran görüntüsüne bak. Sonra kendi
değişikliğini eleştir: neyi bozabilir, hangi test bunu yakalar? Büyük ekran
değişikliğini, işi yapmamış ayrı bir ajana da incelet.

Önemli bir karar değişince ya da bir aşama bitince `docs/history.md` dosyasını
güncelle: yeni oturum projeyi yalnızca buradan tanır.
