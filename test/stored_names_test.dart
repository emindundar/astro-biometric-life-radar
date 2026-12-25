import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:flutter_test/flutter_test.dart';

const stored =
    'Adana,Adıyaman,Afyonkarahisar,Ağrı,Aksaray,Amasya,'
    'Ankara,Antalya,Ardahan,Artvin,Aydın,Balıkesir,'
    'Bartın,Batman,Bayburt,Bilecik,Bingöl,Bitlis,'
    'Bolu,Burdur,Bursa,Çanakkale,Çankırı,Çorum,'
    'Denizli,Diyarbakır,Düzce,Edirne,Elazığ,Erzincan,'
    'Erzurum,Eskişehir,Gaziantep,Giresun,Gümüşhane,Hakkari,'
    'Hatay,Iğdır,Isparta,İstanbul,İzmir,Kahramanmaraş,'
    'Karabük,Karaman,Kars,Kastamonu,Kayseri,Kilis,'
    'Kırıkkale,Kırklareli,Kırşehir,Kocaeli,Konya,Kütahya,'
    'Malatya,Manisa,Mardin,Mersin,Muğla,Muş,'
    'Nevşehir,Niğde,Ordu,Osmaniye,Rize,Sakarya,'
    'Samsun,Siirt,Sinop,Sivas,Şanlıurfa,Şırnak,'
    'Tekirdağ,Tokat,Trabzon,Tunceli,Uşak,Van,'
    'Yalova,Yozgat,Zonguldak,Amsterdam,Bakü,Berlin,'
    'Brüksel,Frankfurt,Hamburg,Köln,Lefkoşa,Londra,'
    'Münih,New York,Paris,Sofya,Stuttgart,Viyana,'
    'Zürih';

void main() {
  test('names already stored on phones are never renamed or removed', () {
    expect(
      Energy.values.map((e) => e.name),
      containsAll(['low', 'mid', 'high']),
    );
    expect(cities.map((c) => c.name), containsAll(stored.split(',')));
  });
}
