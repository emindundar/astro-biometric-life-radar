import 'reading.dart';

const dayPlans = {
  Mover.sun: [
    [
      'Kendini göstereceğin bir işin varsa bu güne yakışır.',
      'En çok önem verdiğin işi günün en aydınlık saatine koy.',
    ],
    [
      'Herkese yetişmeye çalışma. Bu güne tek bir öncelik yaz.',
      'Planına bir boşluk bırak, kendine de sıra gelsin.',
    ],
  ],
  Mover.mercury: [
    [
      'Uzun zamandır yazmadığın mesajı, sormadığın soruyu bu güne koy.',
      'Anlatmak istediğin bir fikir varsa onu bu güne sakla.',
    ],
    [
      'Önemli sözleri kısa tut. Bir şeyi göndermeden önce ikinci kez oku.',
      'Buluşma saatini ve yerini bir kez daha teyit et.',
    ],
  ],
  Mover.venus: [
    [
      'Bir buluşma, küçük bir hediye ya da gönül alma bu güne yakışır.',
      'Güzel bir şeye zaman ayır: bir çiçek, bir şarkı, özenli bir sofra.',
    ],
    [
      'Güzel bir şeyi aceleye getirme. Keyfin için yarım saati boş bırak.',
      'Beğendiğin bir şeye karar vermeden önce bir gün bekle.',
    ],
  ],
  Mover.mars: [
    [
      'Bir türlü başlayamadığın işin ilk adımını bu güne sakla.',
      'Hareket isteyen bir işin varsa bu güne yaz.',
    ],
    [
      'Planı seyrek tut. Araya kısa bir yürüyüş sığsın.',
      'Aceleye gelmeyecek işleri başka bir güne kaydır.',
    ],
  ],
  Mover.jupiter: [
    [
      'Merak ettiğin yeni bir şeyin ilk denemesi için bu güne yer ayır.',
      'Büyük bir hayalini birine anlatmak için bu günü seç.',
    ],
    [
      'Her davete evet dememek için planını önceden seç.',
      'Listeni yarıya indir, kalan yarısı daha iyi olur.',
    ],
  ],
  Mover.saturn: [
    [
      'Sabır isteyen bir işi bu güne koy, sonunda bir kez dönüp emeğine bak.',
      'Uzun soluklu bir işin sıradaki basamağını bu güne yaz.',
    ],
    [
      'Büyük işi üçe böl. Bu güne yalnızca birincisini yaz.',
      'Az söz ver, verdiğini tut. Bu gün için bu kadarı yeter.',
    ],
  ],
};

const housePlans = [
  [
    'Yalnızca kendin için bir on dakika ayır.',
    'Sana yakıştığını düşündüğün bir şey giy.',
    'Yeni bir şeye kendi usulünle başla.',
  ],
  [
    'Elindeki güzel bir şeyi yeniden kullan.',
    'Çok sevdiğin bir tadı acele etmeden çıkar.',
    'Kullanmadığın bir şeyi elden geçir.',
  ],
  [
    'Birine kısa bir selam gönder.',
    'Merak ettiğin küçük bir şeyi öğren.',
    'Yakınında hiç bakmadığın bir yere uğra.',
  ],
  [
    'Yaşadığın yerde bir köşeyi güzelleştir.',
    'Aileden birinin sesini duy.',
    'Eski bir fotoğrafa bak, hikâyesini hatırla.',
  ],
  [
    'Yalnızca eğlencesine bir şey yap.',
    'Bir oyun, bir şarkı ya da bir resim için yer aç.',
    'Seni en çok güldüren kişiyle konuş.',
  ],
  [
    'Küçük bir düzenlemeyi bu güne bırak.',
    'Beş dakikalık üç işi art arda bitir.',
    'Her gün işini zorlaştıran küçük bir şeyi düzelt.',
  ],
  [
    'Birine "beraber yapalım mı?" diye sor.',
    'Sevdiğin birine ne istediğini sor, sonuna kadar dinle.',
    'Bir işi ikiye böl, yarısını paylaş.',
  ],
  [
    'Güvendiğin biriyle biraz uzun konuş.',
    'Ödünç aldığın bir şeyi geri ver.',
    'İçinde kalan bir cümleyi yaz, göndermesen de olur.',
  ],
  [
    'Hiç geçmediğin bir sokaktan geç.',
    'Başka bir ülkeden bir şarkı dinle.',
    'Bir kitabın ya da bir konunun ilk sayfasını aç.',
  ],
  [
    'Bir hedefinin en küçük adımını seç.',
    'Emek verdiğin bir işi birine göster.',
    'Bir işin bitmiş hâlini tek cümleyle yaz.',
  ],
  [
    'Bir arkadaşınla küçük bir plan yap.',
    'Uzun zamandır görmediğin birini hatırla, selam gönder.',
    'Aynı şeyi seven insanların yanında biraz vakit geçir.',
  ],
  [
    'Bir saati kimseye söz vermeden sakla.',
    'Akşamı sessiz tut, erken yavaşla.',
    'Aklından geçenleri bir kâğıda dök, sonra bırak.',
  ],
];
