# Astro

Türkçe günlük kart uygulaması (Flutter). Hedef: mağazaya çıkmak ve abonelikle
para kazanmak. Metin değiştirmeden önce `docs/content-rules.md` oku.

Ürün, görünüm ve aşamalar: @docs/design.md

Geçmiş, nedenler ve sıradaki işler: @docs/history.md

## Kurallar
- Beden karar verir, gökyüzü anlatır. Sohbet botu ve canlı metin üretimi yok.
- Kullanıcı verisi telefondan çıkmaz. Ağ isteği, analiz ya da reklam paketi
  eklemek tasarım değişikliğidir: önce `docs/design.md` güncellenir ve sorulur.
- Hata gizlenmez: hesaplanamayan ya da seçilmeyen şey için uydurma değer dönülmez.
- Önce başarısız test, sonra kod. Bulunan her hata için bir test kalır.
- Ürün ve teknik kararları kendin ver, en düşük riskli olanı seç. Şunlar için sor:
  ödeme, mağaza hesabı, yayın, `main`'e birleştirme.
- Kullanıcıya Türkçe, kısa ve sade yaz. Katılmadığın yeri açıkça söyle.
- Depo herkese açık: kişisel bilgi, anahtar ve konuşma dökümü koyma.

## Bitti demeden önce
```bash
dart format lib test && flutter analyze && flutter test
```
Ekran değiştiyse uygulamayı çalıştır ve ekran görüntüsüne bak. Sonra kendi
değişikliğini eleştir: neyi bozabilir, hangi test bunu yakalar? Büyük ekran
değişikliğini, işi yapmamış ayrı bir ajana da incelet.

Önemli bir karar değişince ya da bir aşama bitince `docs/history.md` dosyasını
güncelle: yeni oturum projeyi yalnızca buradan tanır.
