import 'touch.dart';

const planetNames = {
  Planet.sun: 'Güneş',
  Planet.moon: 'Ay',
  Planet.mercury: 'Merkür',
  Planet.venus: 'Venüs',
  Planet.mars: 'Mars',
  Planet.jupiter: 'Jüpiter',
  Planet.saturn: 'Satürn',
  Planet.uranus: 'Uranüs',
  Planet.neptune: 'Neptün',
  Planet.pluto: 'Plüton',
  Planet.rising: 'Yükselen',
};

const _withYours = {
  Planet.sun: 'Güneş\'inle',
  Planet.moon: 'Ay\'ınla',
  Planet.mercury: 'Merkür\'ünle',
  Planet.venus: 'Venüs\'ünle',
  Planet.mars: 'Mars\'ınla',
  Planet.jupiter: 'Jüpiter\'inle',
  Planet.saturn: 'Satürn\'ünle',
  Planet.uranus: 'Uranüs\'ünle',
  Planet.neptune: 'Neptün\'ünle',
  Planet.pluto: 'Plüton\'unla',
  Planet.rising: 'yükseleninle',
};

const _returns = {
  Planet.sun: 'Güneş dönüşün',
  Planet.moon: 'Ay dönüşün',
  Planet.mercury: 'Merkür dönüşün',
  Planet.venus: 'Venüs dönüşün',
  Planet.mars: 'Mars dönüşün',
  Planet.jupiter: 'Jüpiter dönüşün',
  Planet.saturn: 'Satürn dönüşün',
  Planet.uranus: 'Uranüs dönüşün',
  Planet.neptune: 'Neptün dönüşün',
  Planet.pluto: 'Plüton dönüşün',
};

const angleNames = {
  0: 'kavuşum',
  60: 'altmışlık',
  90: 'kare',
  120: 'üçgen',
  180: 'karşıt',
};

const _movers = {
  Planet.sun: 'Güneş, astrolojide neyin aydınlandığını anlatır.',
  Planet.moon: 'Ay, astrolojide gün içinde değişen duyguları anlatır.',
  Planet.mercury: 'Merkür, astrolojide konuşmayı ve düşünmeyi anlatır.',
  Planet.venus: 'Venüs, astrolojide sevgiyi ve zevkleri anlatır.',
  Planet.mars: 'Mars, astrolojide isteği ve harekete geçmeyi anlatır.',
  Planet.jupiter: 'Jüpiter, astrolojide genişlemeyi ve merakı anlatır.',
  Planet.saturn: 'Satürn, astrolojide emeği ve sınır koymayı anlatır.',
  Planet.uranus: 'Uranüs, astrolojide değişikliği ve özgürlüğü anlatır.',
  Planet.neptune: 'Neptün, astrolojide hayal gücünü ve sezgiyi anlatır.',
  Planet.pluto: 'Plüton, astrolojide yavaş ve derin dönüşümü anlatır.',
};

const _points = {
  Planet.sun: 'Sendeki Güneş, kendin olma hâlin.',
  Planet.moon: 'Sendeki Ay, neyle rahatladığın.',
  Planet.mercury: 'Sendeki Merkür, nasıl düşündüğün.',
  Planet.venus: 'Sendeki Venüs, nasıl sevdiğin.',
  Planet.mars: 'Sendeki Mars, nasıl harekete geçtiğin.',
  Planet.jupiter: 'Sendeki Jüpiter, neye inanıp büyüdüğün.',
  Planet.saturn: 'Sendeki Satürn, neye emek verdiğin.',
  Planet.uranus: 'Sendeki Uranüs, nerede farklı olduğun.',
  Planet.neptune: 'Sendeki Neptün, neyi hayal ettiğin.',
  Planet.pluto: 'Sendeki Plüton, neyi baştan kurduğun.',
  Planet.rising: 'Yükselenin, dünyaya nasıl göründüğün.',
};

const angleTexts = {
  0: 'Kavuşumda ikisi aynı yerde buluşur.',
  60: 'Altmışlık açı, ikisinin kolay anlaştığını anlatır.',
  90: 'Kare açı, ikisinin birbirini dürttüğünü anlatır.',
  120: 'Üçgen açı, ikisinin birlikte aktığını anlatır.',
  180: 'Karşıt açı, ikisinin karşılıklı durup tarttığını anlatır.',
};

String touchTitle(Touch touch) => touch.isReturn
    ? _returns[touch.mover]!
    : '${planetNames[touch.mover]}, '
          '${touch.mover == touch.point ? 'doğum ' : ''}'
          '${_withYours[touch.point]} '
          '${angleNames[touch.angle]}';

String touchText(Touch touch) => touch.isReturn
    ? '${_movers[touch.mover]} Dönüş, onun doğduğun andaki yerine yeniden '
          'gelmesi demektir.'
    : '${_movers[touch.mover]} ${_points[touch.point]} ${angleTexts[touch.angle]}';
