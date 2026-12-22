// Every sentence here is written in advance and must follow
// docs/content-rules.md. Nothing is generated while the app runs.

import 'daily_card.dart';

class Archetype {
  const Archetype(this.name, this.meaning, this.energy);

  final String name;

  /// Says openly what picking the card tells the app.
  final String meaning;
  final Energy energy;
}

/// Two per energy level.
const archetypes = [
  Archetype('Yorgun Gezgin', 'Pilim az', Energy.low),
  Archetype('Sessiz Sanatçı', 'Bugün ağırdan alıyorum', Energy.low),
  Archetype('Sakin Kaptan', 'Fena değilim', Energy.mid),
  Archetype('Meraklı Yolcu', 'İdare ederim', Energy.mid),
  Archetype('Neşeli Kaşif', 'Pilim dolu', Energy.high),
  Archetype('Cesur Dağcı', 'Enerjim yerinde', Energy.high),
];

/// The house in one word: [house - 1].
const topics = [
  'Sen',
  'Değerlerin',
  'İletişim',
  'Yuva',
  'Keyif',
  'Düzen',
  'İlişkiler',
  'Güven',
  'Keşif',
  'Hedefler',
  'Arkadaşlar',
  'Dinlenme',
];

/// What the moon's house stands for: [house - 1][variant].
const skyTexts = [
  [
    'Astrolojide bu ev seni, duruşunu ve ilk izlenimi anlatır.',
    'Bu ev "ben ne istiyorum?" sorusuyla anılır.',
  ],
  [
    'Astrolojide bu ev değer verdiğin şeyleri ve konforu anlatır.',
    'Bu ev emeğinin karşılığı ve özgüvenle anılır.',
  ],
  [
    'Astrolojide bu ev konuşmayı, mesajları ve yakın çevreyi anlatır.',
    'Bu ev merak, öğrenme ve kısa yollarla anılır.',
  ],
  [
    'Astrolojide bu ev yuvayı, aileyi ve kökleri anlatır.',
    'Bu ev "nerede rahatım?" sorusuyla anılır.',
  ],
  [
    'Astrolojide bu ev neşeyi, oyunu ve yaratıcılığı anlatır.',
    'Bu ev keyif aldığın şeyler ve kalbinin sesiyle anılır.',
  ],
  [
    'Astrolojide bu ev düzeni ve günlük alışkanlıkları anlatır.',
    'Bu ev küçük işler ve onları toparlama isteğiyle anılır.',
  ],
  [
    'Astrolojide bu ev ikili ilişkileri ve ortaklıkları anlatır.',
    'Bu ev karşındakini duymak ve orta yolu bulmakla anılır.',
  ],
  [
    'Astrolojide bu ev derinleşmeyi ve bırakmayı anlatır.',
    'Bu ev güven, paylaşmak ve yenilenmekle anılır.',
  ],
  [
    'Astrolojide bu ev ufku, yolu ve büyük resmi anlatır.',
    'Bu ev yeni fikirler ve keşfetme isteğiyle anılır.',
  ],
  [
    'Astrolojide bu ev işi, hedefleri ve görünür olmayı anlatır.',
    'Bu ev emek verdiğin yol ve sorumluluklarla anılır.',
  ],
  [
    'Astrolojide bu ev arkadaşları, ekibi ve umutları anlatır.',
    'Bu ev birlikte yapılan işler ve hayallerle anılır.',
  ],
  [
    'Astrolojide bu ev dinlenmeyi ve iç dünyanı anlatır.',
    'Bu ev sessizlik, sezgi ve yalnız kalma isteğiyle anılır.',
  ],
];

/// What to do with it: [house - 1][energy][variant].
const adviceTexts = [
  [
    [
      'Kendini göstermek zorunda değilsin. Bugün tek bir işi bitirmen yeter.',
      'Pilin azken kendine karşı da nazik ol. Bir randevuyu hafifletebilirsin.',
    ],
    [
      'Bugün kendin için küçük bir şey seç ve onu takvimine yaz.',
      'Bir isteğini sade bir cümleyle söylemeyi dene.',
    ],
    [
      'Ertelediğin o ilk adım için güzel bir gün. Küçük başla.',
      'Enerjin yerindeyken fikrini toplantıda ilk sen söyleyebilirsin.',
    ],
  ],
  [
    [
      'Sevdiğin bir içecek ve on dakikalık mola bugün iyi bir plan.',
      'Büyük alışveriş kararlarını dinlenmiş bir güne bırakabilirsin.',
    ],
    [
      'Bugün masanı ya da çantanı sana iyi gelecek şekilde düzenle.',
      'İyi yaptığın bir şeyi fark et ve kendine bunu söyle.',
    ],
    [
      'Emek verdiğin bir işi görünür kılmak için bugün bir adım at.',
      'Uzun süredir ertelediğin o düzenlemeyi bugün bitirebilirsin.',
    ],
  ],
  [
    [
      'Her mesaja hemen dönmek zorunda değilsin. Önemli olan ikisini seç.',
      'Uzun konuşmaları yarına bırak, bugün kısa cümleler yeter.',
    ],
    [
      'Bir süredir yazmadığın birine kısa bir selam gönder.',
      'Bugün yeni bir şey öğrenmek için on beş dakika ayır.',
    ],
    [
      'Aklındaki konuyu bugün anlatabilirsin. Önce üç maddeyle yaz.',
      'Enerjini bir sunuma, yazıya ya da güzel bir sohbete harca.',
    ],
  ],
  [
    [
      'Akşamı sade tut. Rahat bir köşe ve erken uyku bugünün hediyesi.',
      'Evdeki işler bekleyebilir. Önce biraz otur.',
    ],
    [
      'Evde tek bir köşeyi toparla, gerisini dert etme.',
      'Ailenden ya da ev bildiğin birinden bugün bir haber al.',
    ],
    [
      'Evde ertelediğin o küçük tamiratı bugün hallet.',
      'Sevdiklerini bir araya getirecek bir plan yapabilirsin.',
    ],
  ],
  [
    [
      'Keyif bugün küçük olsun: sevdiğin bir şarkı ya da kısa bir dizi.',
      'Üretmek zorunda değilsin. Başkasının yaptığı güzel bir şeyi izle.',
    ],
    [
      'Bugün işin arasına yirmi dakikalık bir keyif molası koy.',
      'Uzun zamandır yapmadığın bir hobine kısa bir uğra.',
    ],
    [
      'Yaratıcı işini günün ilk saatlerine al, akışına güven.',
      'Bugün birini güldür. Enerjin bulaşıcı.',
    ],
  ],
  [
    [
      'Zor işi öğleden sonraya bırak, sabaha kolay bir iş koy.',
      'Listenden iki maddeyi yarına taşı. Bugün o kadarı yeter.',
    ],
    [
      'Üç küçük işi peş peşe bitir, sonra kısa bir mola ver.',
      'Yarın sabahını kolaylaştıracak bir şeyi bu akşam hazırla.',
    ],
    [
      'Gözünde büyüyen o işe bugün yirmi beş dakika ver.',
      'Enerjin varken düzenini kur, haftanın kalanı rahatlasın.',
    ],
  ],
  [
    [
      'Hassas konuları dinlenmiş bir güne bırakmak ikinize de iyi gelir.',
      'Bugün anlatmak yerine sessizce yan yana olmak da yeter.',
    ],
    [
      'Bugün birine "sen ne düşünüyorsun?" diye sor ve sonuna kadar dinle.',
      'Bir anlaşmada küçük bir orta yol öner.',
    ],
    [
      'Birlikte yapmak istediğiniz o şeyi bugün sen teklif et.',
      'İş ortağınla ertelediğin planı masaya koyabilirsin.',
    ],
  ],
  [
    [
      'Derin konular bugün ağır gelebilir. Kendine biraz alan bırak.',
      'Artık kullanmadığın tek bir şeyi elden çıkar, gerisi kalsın.',
    ],
    [
      'Aklında dönen konuyu kâğıda dök, sonra defteri kapat.',
      'Güvendiğin birine bugün küçük bir şey anlat.',
    ],
    [
      'Dolabını ya da dosyalarını sadeleştir. Hafiflik hissi iyi gelir.',
      'Odak isteyen bir işe bildirimleri kapatıp dal.',
    ],
  ],
  [
    [
      'Uzaklara gitmeye gerek yok. Pencereden bakıp hayal kurmak da olur.',
      'Yeni bir şeye başlamak yerine sevdiğin bir kitaba dön.',
    ],
    [
      'Eve dönerken farklı bir sokaktan geç.',
      'Bugün bildiğinden farklı bir fikri merakla dinle.',
    ],
    [
      'Merak ettiğin o kursa ya da geziye bugün göz at.',
      'Büyük resmi bugün çiz: üç ay sonrası için tek bir cümle yaz.',
    ],
  ],
  [
    [
      'Bugün parlamak zorunda değilsin. En önemli tek işi seç.',
      'Yeni sorumluluk almadan önce bir gece uyumayı seç.',
    ],
    [
      'Yöneticine ya da ekibine kısa bir durum özeti gönder.',
      'Bu haftaki hedefini tek cümleye indir ve görünür bir yere yaz.',
    ],
    [
      'Yaptığın işi anlatmak için güzel bir gün. Kendini saklama.',
      'Zor görünen o toplantıyı bugün iste, hazırlığın yeter.',
    ],
  ],
  [
    [
      'Kalabalık plana "bugün pas" demek de bir cevaptır.',
      'Grup sohbetini sessize al, tek bir arkadaşınla konuş.',
    ],
    [
      'Bir arkadaşına kahve teklif et, plan kısa olsun.',
      'Ekipten birine bugün içten bir teşekkür et.',
    ],
    [
      'İnsanları bir araya getirme işi bugün sana yakışır.',
      'Hayalini kurduğun bir fikri bugün bir arkadaşına anlat.',
    ],
  ],
  [
    [
      'Bugünün işi dinlenmek. Telefonu bu gece biraz erken bırak.',
      'Sessiz bir yarım saat bugün her plandan değerli.',
    ],
    [
      'Kısa bir yürüyüş yap, kulaklıksız olsun.',
      'Yatmadan önce günden aklında kalan bir güzel anı yaz.',
    ],
    [
      'Enerjini sessiz bir işe ver: yazmak, düzenlemek, düşünmek.',
      'Kimseye söylemeden birine küçük bir iyilik yap.',
    ],
  ],
];
