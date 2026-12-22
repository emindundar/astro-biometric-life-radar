# Astro

Türkçe günlük kart uygulaması (Flutter). Önce `docs/design.md`, metin
değiştirmeden önce `docs/content-rules.md` oku.

## Kurallar
- Beden karar verir, gökyüzü anlatır. Sohbet botu ve canlı metin üretimi yok.
- Kullanıcı verisi telefondan çıkmaz. Ağ isteği, analiz ya da reklam paketi
  eklemek tasarım değişikliğidir: önce `docs/design.md` güncellenir ve sorulur.
- Hata gizlenmez: hesaplanamayan şey için uydurma değer dönülmez.
- Önce başarısız test, sonra kod. Bulunan her hata için bir test kalır.
- Ürün ve teknik kararları kendin ver, en düşük riskli olanı seç. Şunlar için sor:
  ödeme, mağaza hesabı, yayın, `main`'e birleştirme.

## Bitti demeden önce
```bash
dart format lib test && flutter analyze && flutter test
```
Ekran değiştiyse uygulamayı çalıştır ve ekran görüntüsüne bak. Sonra kendi
değişikliğini eleştir: neyi bozabilir, hangi test bunu yakalar?
