# Tasarım eleştirisi ve plan

26 Aralık 2026. Kullanıcı: "Her şey tek ekranda alt alta kart; bu uygulamayı acemi gösteriyor."
Haklıydı. Aşağıdaki karşılaştırma uygulamaların kendisi kurulmadan, inceleme yazılarından yapıldı.

## Eski ekranın kusurları
| Kusur | Neden kötü |
|---|---|
| On ayrı kart tek listede, hepsi aynı ağırlıkta | Göz neye bakacağını bilmez; en değerli şey olan burç yorumu, cep ile takvimin arasında kaybolur |
| Bir ekranda iki, bazen üç kırmızı buton | "Tek ekran, tek iş" kuralımızı biz bozmuştuk |
| Burç, harita ve ayarlar "Haritam" düğmesinin arkasında | Uygulamanın kalbi, ayarların yanında saklıydı |
| Gökyüzü özellikleri kart cevaplanmadan görülmüyordu | Yeni kullanıcı onların varlığını bilmez |
| Her yeni özellik listeyi uzatıyordu | Bu yapı büyüyemezdi |

## Sektörle karşılaştırma
- **Finch** (evcil hayvanlı öz bakım): karakteri her işe katması övülüyor, ama ana ekranı
  "hiyerarşisi yok" ve kalabalık diye [eleştiriliyor](https://ixd.prattsi.org/2025/09/design-critique-finch-ios-app-2/).
  Bizim düştüğümüz tuzak buydu.
- **CHANI** ve **Co-Star:** altta gezinme çubuğu, ana ekranda yalnızca günün yorumu, harita ayrı yerde
  ([CHANI](https://screensdesign.com/showcase/chani-your-astrology-guide),
  [Co-Star](https://screensdesign.com/apps/costar-personalized-astrology/)).
- **Apple'ın kuralı:** alt çubuk bölümler arasında gezmek içindir, beş ya da daha az sekme olur, adları
  hep görünür ([Apple](https://developer.apple.com/design/human-interface-guidelines/tab-bars.md)).

## Yeni düzen
1. **Bugün:** günlük kart. Cevaptan sonra liste değil bir sahne: Pilo, günün yorumunun başı, öğüt, hafta.
2. **Burcum:** Yorumum, Haritam, İkiniz. Alt çubukta kişinin kendi burç oyuncağı durur.
3. **Gökyüzü:** şehrin üstündeki gerçek gökyüzü; altında teleskop, takvim, posta kutusu ve kamera.
4. **Günlüğüm:** İşlerim ve Günlerim.
5. **Ayarlar:** yalnızca ayar. Dişli düğmesi her bölümde aynı yerde.

Kart çevrilirken alt çubuk gizlenir: o yirmi saniye oyundur, bölünmez. İlk kartta da görünmez.

## Kurallar (yeni özellik eklerken)
- Yeni özellik ana ekrana kart olarak eklenmez; dört bölümden birinin içine girer.
- Bir ekranda en çok bir kırmızı buton.
- Bugün ekranında aynı anda tek bir "sana özel" çağrı durur: gelen mektup, yoksa uyku.
- Yan yana üç şey varsa liste değil, dokununca yerinde değişen 3B nesne olur.

## Hâlâ zayıf olanlar
- Yorum sayfası uzun; hava, Ay ve "neden böyle" aşağıda kalıyor.
- Gerçek kullanıcıyla sınanmadı. 50-100 kişilik denemede bakılacak: Gökyüzü bölümü açılıyor mu?
