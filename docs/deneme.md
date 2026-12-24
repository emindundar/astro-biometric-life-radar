# Deneme planı

Tek soru: **insanlar 7 gün sonra hâlâ açıyor mu?** Apple hesabı olmadığı için deneme
Android'le başlar; iPhone hesap açılınca eklenir.

## Neden Google Play kapalı testi
Yeni kişisel Play hesabı, yayından önce en az 12 kişiyle kesintisiz 14 günlük kapalı
test ister. Deneme burada yapılırsa bu şart da karşılanır. Kayıt bir kez 25 dolar; hesabı
açan 18 yaşından büyük olmalı, Google kimlik isteyebilir ve bir Android telefon doğrulatır.
(Kaynak: Play Console yardımı, 14151465 ve 6112435; 23 Aralık 2026'da okundu.)

## Başlamadan önce
1. Kalıcı imza anahtarı (hazır, 23 Aralık 2026). GitHub'da `ANDROID_KEYSTORE` (PKCS12 dosyası, base64; anahtarın
   adı `pilo`) ve `ANDROID_KEY_PASSWORD`. Anahtarın yedeği depo dışında saklanır.
2. Kalıcı uygulama kimliği: `app.pilo.ay` (Play'de boş olduğu ilk yüklemede kesinleşir).
   Kimlik sonradan değişirse telefon onu başka uygulama sayar, yıldızlar taşınmaz.
3. Google Play hesabı. Gizlilik metninin web adresi ve iletişim adresi.
4. Google Cloud'daki "Astro" projesi yayına alınır (Audience, "Publish app"). Alınmazsa yalnızca
   listeye eklenen hesaplar Google ile girebilir ve izin yedi günde bir düşer.
   Play kendi anahtarıyla imzalar: Play Console'daki SHA-1 için ikinci bir Android kimliği açılır.
5. En az bir gerçek Android telefonda bütün akış.

## Derleme
`develop` üzerinde `deneme-1`, `deneme-2` gibi bir etiket gönderilir. CI `apk` ve
`google-play` dosyalarını üretir. Anahtar yoksa derleme durur.

## Kimler
16 yaş ve üstü 50-100 kişi; çoğu 25-40 yaş, çalışan. Yarısı yakın çevreden olmasın: tanıdık,
kibarlıktan açar. 14 gün boyunca testten çıkmamaları gerekir, bu yüzden 12'den çok kişi çağır.

## Ölçüm
Uygulama hiçbir şey göndermez, bu yüzden sonuç sorularak öğrenilir. Her cevap bir yıldız
olduğu için **"Gökyüzün" ekranının görüntüsü** kaç gün gelindiğini gösterir; doğum bilgisi
içermez. Yıldıza dokunulursa tarih ve enerji görünür, bu yüzden dokunulmadan çekilir.

| Gün | Ne sorulur |
|---|---|
| 1 | Kurulum yolunda takıldığın yer oldu mu? |
| 8 | Gökyüzünün görüntüsünü atar mısın? En son ne zaman açtın? |
| 15 | Yine görüntü. Yarın kaybolsa özler miydin? Bir arkadaşına nasıl anlatırdın? |

Hatırlatma mesajı atılmaz: açtıran mesaj olursa sonuç bozulur. Cevap vermeyen "bıraktı" sayılır.

**Karar** (sınırlar bizim seçimimiz, sektör ölçüsü değil), 8. günde son iki günde açanlar:
- %30 ve üstü: aboneliğe geç.
- %15-30: bırakanlarla konuş, düzelt, yeni kişilerle yeniden dene.
- %15'in altı: yeni özellik ekleme; günlük kartın kendisi değişmeli.

## Davet metni
> Her sabah 20 saniyelik küçük bir uygulama yapıyoruz. İki hafta denemeni isteriz. Canın
> istediğinde aç, istemediğinde açma; bizim için ikisi de cevap. Bir hafta ve iki hafta sonra
> birer kısa soru soracağız. Bilgilerin telefonunda kalır. 16 yaş ve üzeri için.
