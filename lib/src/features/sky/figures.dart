import 'dart:ui';

/// A picture seven stars draw. Texts follow docs/content-rules.md.
class SkyFigure {
  const SkyFigure(this.name, this.line, this.points, this.edges);

  final String name;

  /// What Pilo says when it is complete.
  final String line;

  /// In a 100 by 100 square, in the order the stars arrive.
  final List<Offset> points;

  /// Pairs of indexes into [points].
  final List<(int, int)> edges;
}

const starsPerFigure = 7;

/// Everyday things from home, not the classic constellations.
const figures = [
  SkyFigure(
    'Çay bardağı',
    'İnce belli! Bunu birlikte demledik.',
    [
      Offset(30, 28),
      Offset(60, 56),
      Offset(33, 90),
      Offset(76, 7),
      Offset(70, 28),
      Offset(40, 56),
      Offset(67, 90),
    ],
    [(0, 4), (4, 1), (1, 6), (6, 2), (2, 5), (5, 0), (3, 2)],
  ),
  SkyFigure(
    'Kedi',
    'Mırr! Bu kedi artık senin gökyüzünde uyuyor.',
    [
      Offset(20, 62),
      Offset(80, 62),
      Offset(40, 32),
      Offset(50, 86),
      Offset(60, 32),
      Offset(22, 12),
      Offset(78, 12),
    ],
    [(5, 2), (2, 4), (4, 6), (6, 1), (1, 3), (3, 0), (0, 5)],
  ),
  SkyFigure(
    'Uçurtma',
    'İpini sıkı tut, rüzgâr güzel.',
    [
      Offset(56, 95),
      Offset(24, 34),
      Offset(50, 62),
      Offset(43, 84),
      Offset(76, 34),
      Offset(58, 74),
      Offset(50, 6),
    ],
    [(6, 4), (4, 2), (2, 1), (1, 6), (6, 2), (1, 4), (2, 5), (5, 3), (3, 0)],
  ),
  SkyFigure(
    'Martı',
    'Simidini saklasan iyi olur!',
    [
      Offset(50, 48),
      Offset(28, 22),
      Offset(58, 72),
      Offset(95, 42),
      Offset(5, 42),
      Offset(42, 72),
      Offset(72, 22),
    ],
    [(4, 1), (1, 0), (0, 6), (6, 3), (0, 5), (5, 2), (2, 0)],
  ),
  SkyFigure(
    'Lale',
    'Gökyüzünde bahar var.',
    [
      Offset(50, 92),
      Offset(24, 64),
      Offset(50, 54),
      Offset(74, 14),
      Offset(76, 64),
      Offset(50, 30),
      Offset(26, 14),
    ],
    [(6, 5), (5, 3), (3, 2), (2, 6), (2, 0), (0, 1), (0, 4)],
  ),
  SkyFigure(
    'Yelkenli',
    'Rota belli: neresi güzelse orası.',
    [
      Offset(28, 86),
      Offset(88, 64),
      Offset(50, 64),
      Offset(12, 64),
      Offset(80, 46),
      Offset(72, 86),
      Offset(50, 10),
    ],
    [(3, 2), (2, 1), (1, 5), (5, 0), (0, 3), (6, 2), (6, 4), (4, 2)],
  ),
  SkyFigure(
    'Şemsiye',
    'Yağmur yağsa da neşemiz ıslanmaz.',
    [
      Offset(50, 80),
      Offset(10, 46),
      Offset(30, 80),
      Offset(50, 46),
      Offset(90, 46),
      Offset(40, 91),
      Offset(50, 10),
    ],
    [(6, 1), (6, 4), (1, 3), (3, 4), (6, 3), (3, 0), (0, 5), (5, 2)],
  ),
  SkyFigure(
    'Balık',
    'Göz kırptı, gördün mü?',
    [
      Offset(38, 24),
      Offset(94, 74),
      Offset(8, 50),
      Offset(70, 50),
      Offset(38, 76),
      Offset(94, 26),
      Offset(27, 44),
    ],
    [(2, 0), (0, 3), (3, 4), (4, 2), (3, 5), (5, 1), (1, 3)],
  ),
  SkyFigure(
    'Mektup',
    'İçinde kocaman bir selam var.',
    [
      Offset(10, 78),
      Offset(64, 46),
      Offset(90, 24),
      Offset(36, 46),
      Offset(90, 78),
      Offset(50, 57),
      Offset(10, 24),
    ],
    [
      (6, 2),
      (2, 4),
      (4, 0),
      (0, 6),
      (6, 3),
      (3, 5),
      (5, 1),
      (1, 2),
      (0, 3),
      (4, 1),
    ],
  ),
  SkyFigure(
    'Dağ',
    'Zirvede manzara güzel, çay molası şart.',
    [
      Offset(6, 84),
      Offset(50, 54),
      Offset(59, 34),
      Offset(94, 84),
      Offset(34, 28),
      Offset(75, 34),
      Offset(68, 14),
    ],
    [(0, 4), (4, 1), (1, 2), (2, 6), (6, 5), (5, 3), (3, 0), (2, 5)],
  ),
  SkyFigure(
    'Ev',
    'Işığı yanık, kapısı sana açık.',
    [
      Offset(18, 88),
      Offset(86, 44),
      Offset(50, 88),
      Offset(14, 44),
      Offset(82, 88),
      Offset(50, 64),
      Offset(50, 10),
    ],
    [(6, 3), (6, 1), (3, 1), (3, 0), (0, 2), (2, 4), (4, 1), (2, 5)],
  ),
  SkyFigure(
    'Taç',
    'Bunu sen taktın, çok da yakıştı.',
    [
      Offset(20, 84),
      Offset(70, 54),
      Offset(10, 28),
      Offset(80, 84),
      Offset(30, 54),
      Offset(90, 28),
      Offset(50, 16),
    ],
    [(2, 4), (4, 6), (6, 1), (1, 5), (5, 3), (3, 0), (0, 2)],
  ),
];
