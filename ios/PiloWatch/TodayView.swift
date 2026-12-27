import SwiftUI
import WatchKit

extension Color {
  static let coral = Color(red: 0.85, green: 0.227, blue: 0.169)
  static let cream = Color(red: 1, green: 0.976, blue: 0.925)
  static let night = Color(red: 0.114, green: 0.094, blue: 0.255)

  static func of(_ energy: String?) -> Color {
    switch energy {
    case "low": return Color(red: 0.698, green: 0.706, blue: 0.953)
    case "mid": return Color(red: 0.533, green: 0.843, blue: 0.725)
    case "high": return Color(red: 0.957, green: 0.757, blue: 0.463)
    default: return .cream
    }
  }
}

extension Font {
  static func title(_ size: CGFloat) -> Font {
    .custom("PiloTitle", size: size, relativeTo: .title3)
  }
  static func words(_ size: CGFloat) -> Font {
    .custom("Nunito-ExtraLight", size: size, relativeTo: .body)
  }
}

struct Solid: ButtonStyle {
  @Environment(\.isEnabled) private var isEnabled
  let color: Color
  let ink: Color

  func makeBody(configuration: Configuration) -> some View {
    configuration.label.font(.title(16)).foregroundStyle(isEnabled ? ink : .cream.opacity(0.6))
      .multilineTextAlignment(.center).padding(.horizontal, 10).padding(.vertical, 6)
      .frame(maxWidth: .infinity, minHeight: 40)
      .background(isEnabled ? color : .white.opacity(0.16), in: .rect(cornerRadius: 20))
      .scaleEffect(configuration.isPressed ? 0.95 : 1)
  }
}

struct TodayView: View {
  @EnvironmentObject private var phone: Phone
  @Environment(\.scenePhase) private var phase
  @State private var now = Date()
  @State private var isChanging = false
  @State private var isFresh = false

  var body: some View {
    let day = phone.memory.day(now)
    let energy = day.flatMap(phone.memory.energy)
    NavigationStack {
      page(day, energy).frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .navigation) { sky(energy) }
    }
    .onChange(of: phase) { turnPage() }
    .onReceive(
      NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)
    ) {
      _ in turnPage()
    }
  }

  @ViewBuilder private func page(_ day: Day?, _ energy: String?) -> some View {
    if let day {
      let isAnswered = phone.memory.matched(day) != nil
      if let energy, isAnswered || !isChanging {
        if !isAnswered {
          CardView(
            day: day, headline: phone.memory.headline(day) ?? "",
            advice: phone.memory.advice(day) ?? "",
            answer: { matched in
              guard isToday(day) else { return }
              isFresh = true
              phone.answer(matched, on: day)
            }, change: { isChanging = true })
        } else {
          DoneView(energy: energy, advice: phone.memory.advice(day) ?? "", isFresh: isFresh)
        }
      } else {
        AskView { energy in
          guard isToday(day) else { return }
          phone.pick(energy, on: day)
          isChanging = false
        }
        .id(day.day)
      }
    } else {
      AwayView()
    }
  }

  private func sky(_ energy: String?) -> some View {
    LinearGradient(
      colors: [
        .night,
        energy == nil ? Color(red: 0.24, green: 0.21, blue: 0.52) : .of(energy).opacity(0.45),
      ],
      startPoint: .top, endPoint: .bottom
    ).background(Color.night)
  }

  private func isToday(_ day: Day) -> Bool {
    if Memory.key(Date()) == day.day { return true }
    turnPage()
    return false
  }

  private func turnPage() {
    if Memory.key(now) != Memory.key(Date()) || Date().timeIntervalSince(now) > 3600 {
      (isChanging, isFresh) = (false, false)
    }
    now = Date()
  }
}

struct AwayView: View {
  var body: some View {
    VStack(spacing: 4) {
      Film(name: "hello").frame(maxHeight: 110)
      Text("Telefonunda Astro'yu aç").font(.title(17)).foregroundStyle(Color.cream)
        .multilineTextAlignment(.center)
    }
    .padding(.horizontal, 8)
  }
}

struct AskView: View {
  static let names = ["Düşük", "Orta", "Yüksek"]
  static let (from, sweep) = (150.0, 240.0)

  let done: (String) -> Void
  @State private var turn = 0.5
  @State private var hasTurned = false
  @FocusState private var isHeld: Bool

  private var place: Int { min(2, Int(turn * 3)) }
  private var energy: String? { hasTurned ? Memory.energies[place] : nil }

  var body: some View {
    GeometryReader { space in
      let side = min(space.size.width - 10, space.size.height - 48)
      let center = CGPoint(x: space.size.width / 2, y: space.size.height * 0.65 - 45)
      ZStack {
        Circle().trim(from: 0, to: Self.sweep / 360)
          .stroke(
            AngularGradient(
              colors: Memory.energies.map { .of($0) }, center: .center,
              startAngle: .degrees(0), endAngle: .degrees(Self.sweep)),
            style: StrokeStyle(lineWidth: 11, lineCap: .round)
          )
          .rotationEffect(.degrees(Self.from))
          .frame(width: side - 26, height: side - 26).position(center)
        Film(name: energy ?? "hello").frame(width: side * 0.7)
          .position(x: center.x, y: center.y - side * 0.03)
        Circle().fill(Color.cream).overlay(Circle().fill(Color.of(energy)).padding(4))
          .frame(width: 26, height: 26).shadow(color: .black.opacity(0.4), radius: 3, y: 1)
          .position(spot(center, side / 2 - 13))
      }
      .contentShape(Rectangle())
      .gesture(
        DragGesture(minimumDistance: 0).onChanged { touch in
          slide(to: touch.location, center, side / 2 - 13)
        }
      )
      .focusable()
      .focused($isHeld)
      .digitalCrownRotation(
        $turn, from: 0, through: 1, sensitivity: .low, isContinuous: false,
        isHapticFeedbackEnabled: true
      )
      .onChange(of: turn) { hasTurned = true }
      .onChange(of: place) { WKInterfaceDevice.current().play(.click) }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel("Bugün enerjin nasıl?")
      .accessibilityValue(hasTurned ? Self.names[place] : "Seçilmedi")
      .accessibilityAdjustableAction { way in
        let next = hasTurned ? place + (way == .increment ? 1 : -1) : 1
        choose(max(0, min(2, next)))
      }
    }
    .overlay(alignment: .bottom) {
      VStack(spacing: 3) {
        Text(hasTurned ? Self.names[place] : "Enerjin nasıl?").font(.title(16))
          .foregroundStyle(Color.cream).lineLimit(1).minimumScaleFactor(0.7)
          .frame(maxWidth: 104).accessibilityHidden(true)
        Button(hasTurned ? "Kartı aç" : "Enerjini seç") { energy.map(done) }
          .buttonStyle(Solid(color: .coral, ink: .white)).disabled(!hasTurned)
          .padding(.horizontal, 14)
      }
      .padding(.bottom, 8)
    }
    .dynamicTypeSize(...DynamicTypeSize.xLarge)
    .task { for name in Memory.energies { _ = await Reel.named(name) } }
    .ignoresSafeArea()
    .onAppear { isHeld = true }
  }

  private func choose(_ place: Int) {
    turn = (Double(place) + 0.5) / 3
    hasTurned = true
  }

  private func spot(_ center: CGPoint, _ far: Double) -> CGPoint {
    let angle = (Self.from + turn * Self.sweep) * .pi / 180
    return CGPoint(x: center.x + cos(angle) * far, y: center.y + sin(angle) * far)
  }

  private func slide(to touch: CGPoint, _ center: CGPoint, _ far: Double) {
    let (x, y) = (touch.x - center.x, touch.y - center.y)
    guard abs(hypot(x, y) - far) < 30 else { return }
    let angle = (atan2(y, x) * 180 / .pi - Self.from + 720).truncatingRemainder(dividingBy: 360)
    if angle <= Self.sweep {
      turn = angle / Self.sweep
    } else if min(angle - Self.sweep, 360 - angle) < 15 {
      turn = angle < 300 ? 1 : 0
    } else {
      return
    }
    hasTurned = true
  }
}

struct CardView: View {
  let day: Day
  let headline: String
  let advice: String
  let answer: (Bool) -> Void
  let change: () -> Void

  var body: some View {
    ScrollView {
      VStack(spacing: 8) {
        VStack(spacing: 0) {
          Text(day.topic).font(.words(14)).opacity(0.85)
          Text(headline).font(.title(21))
        }
        .padding(.top, -6)
        Text(advice).font(.words(16)).fixedSize(horizontal: false, vertical: true)
        Button("Uygun") { answer(true) }.buttonStyle(Solid(color: .cream, ink: .night))
          .padding(.top, 4)
        Button("Bana göre değil") { answer(false) }
          .buttonStyle(Solid(color: .cream, ink: .night))
        Button(action: change) {
          Text("Seçimimi değiştir").font(.words(14)).opacity(0.85)
            .frame(maxWidth: .infinity, minHeight: 40).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
      }
      .multilineTextAlignment(.center).foregroundStyle(Color.cream).padding(.horizontal, 8)
    }
  }
}

struct DoneView: View {
  @Environment(\.accessibilityReduceMotion) private var isStill
  let energy: String
  let advice: String
  let isFresh: Bool
  @State private var isDown = false
  @State private var isCheering = false

  var body: some View {
    ScrollView {
      VStack(spacing: 6) {
        Film(name: isCheering ? "cheer" : energy).frame(height: 104)
          .overlay(alignment: .topTrailing) {
            Image(systemName: "checkmark.seal.fill").font(.system(size: 30))
              .foregroundStyle(Color.night, Color.of(energy))
              .scaleEffect(isDown || isStill ? 1 : 3).opacity(isDown ? 1 : 0)
              .rotationEffect(.degrees(-12)).accessibilityLabel("Bugün tamam")
          }
        Text("Yarın görüşürüz!").font(.title(19))
        Text(advice).font(.words(16)).fixedSize(horizontal: false, vertical: true)
      }
      .multilineTextAlignment(.center).foregroundStyle(Color.cream).padding(.horizontal, 8)
    }
    .task {
      guard isFresh else {
        isDown = true
        return
      }
      isCheering = true
      withAnimation(isStill ? nil : .easeIn(duration: 0.22)) { isDown = true }
      try? await Task.sleep(for: .milliseconds(220))
      WKInterfaceDevice.current().play(.success)
      try? await Task.sleep(for: .seconds(4))
      isCheering = false
    }
  }
}
