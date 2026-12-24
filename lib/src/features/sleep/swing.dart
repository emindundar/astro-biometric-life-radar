import 'dart:math';

enum Rock { gentle, hasty }

class Swing {
  static const asleep = 14;
  static const widest = 0.36;

  static const _pull = 5.8;
  static const _drag = 0.6;
  static const _grip = 30.0;
  static const _tooFast = 2.4;
  static const _pushed = 1.5;
  static const _barely = 0.12;

  double angle = 0;
  double speed = 0;
  int drowsy = 0;
  double? _hand;

  bool get isAsleep => drowsy >= asleep;

  bool get isAtRest =>
      _hand == null && angle.abs() < 0.002 && speed.abs() < 0.01;

  void hold(double at) => _hand = at.clamp(-widest, widest);

  void letGo() {
    _hand = null;
    speed = speed.clamp(-0.7, 0.7);
  }

  void push([double by = 0.8]) {
    final climb = 2 * _pull * (1 - cos(angle));
    final most = sqrt(max(0, _pushed * _pushed - climb));
    speed = (speed + (speed < 0 ? -by : by)).clamp(-most, most);
  }

  Rock? tick(double seconds) {
    final step = min(seconds, 1 / 30);
    if (step <= 0) return null;
    final before = angle;
    if (_hand case final hand?) {
      speed += ((hand - angle) * _grip * _grip / 4 - speed * _grip) * step;
    } else {
      speed -= (_pull * sin(angle) + _drag * speed) * step;
    }
    angle += speed * step;
    if (isAtRest) angle = speed = 0;
    if (before == 0 || before.sign == angle.sign) return null;
    return _rock(speed.abs());
  }

  Rock? _rock(double pace) {
    if (isAsleep || pace < _barely) return null;
    if (pace > _tooFast) {
      drowsy = max(0, drowsy - 2);
      return Rock.hasty;
    }
    drowsy++;
    return Rock.gentle;
  }

  void soothe() => drowsy = min(asleep, drowsy + 2);
}
