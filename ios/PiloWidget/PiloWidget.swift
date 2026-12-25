import SwiftUI
import WidgetKit

struct Card {
  let title: String
  let text: String
  let moon: String
  let sky: [Double]
  let energy: String?
  var falls: String?

  static let waiting = Card(
    title: "Burç yorumun hazır", text: "Gökyüzü bugün sana ne diyor? Dokun, bakalım.",
    moon: "Bugün", sky: [], energy: nil)

  static func falling(_ saved: [String: String], at time: Date) -> String? {
    let parts = (saved["falls"] ?? "").split(separator: ":")
    guard parts.count == 2, let start = Double(parts[0]) else { return nil }
    let hour = Int(((time.timeIntervalSince1970 - start) / 3600).rounded(.down))
    guard parts[1].indices.count > hour, hour >= 0 else { return nil }
    switch Array(parts[1])[hour] {
    case "r": return "rain"
    case "s": return "snow"
    case "t": return "storm"
    default: return nil
    }
  }

  static func of(_ day: Date) -> Card {
    let format = DateFormatter()
    format.locale = Locale(identifier: "en_US_POSIX")
    format.calendar = Calendar(identifier: .gregorian)
    format.dateFormat = "yyyy-MM-dd"
    let key = format.string(from: day)
    guard
      let group = Bundle.main.object(forInfoDictionaryKey: "AppGroup") as? String,
      let saved = UserDefaults(suiteName: group)?.dictionary(forKey: "card") as? [String: String],
      let title = saved["title \(key)"], let text = saved["text \(key)"]
    else { return waiting }
    let falls = falling(saved, at: day)
    let words = ["rain": "yağmurlu", "snow": "karlı", "storm": "fırtınalı"]
    let weather = falls.flatMap { words[$0] }.map { "\(saved["city"] ?? "") \($0)" }
    return Card(
      title: title, text: text, moon: weather ?? saved["moon \(key)"] ?? "Bugün",
      sky: (saved["sky \(key)"] ?? "").split(separator: ",").compactMap { Double($0) },
      energy: saved["day"] == key ? saved["energy"] : nil,
      falls: falls)
  }
}

enum Hour: CaseIterable {
  case morning, day, evening, night

  static let begins = [5, 11, 17, 21]

  static func of(_ date: Date) -> Hour {
    switch Calendar.current.component(.hour, from: date) {
    case 5..<11: return .morning
    case 11..<17: return .day
    case 17..<21: return .evening
    default: return .night
    }
  }

  func colors(dark: Bool) -> (top: Color, bottom: Color, hill: Color, text: Color) {
    let ink = Color(hex: 0x2B2140)
    let light = Color(hex: 0xFFF9EC)
    switch (self, dark) {
    case (.morning, false):
      return (Color(hex: 0xFFC9A8), Color(hex: 0xFFEBC9), Color(hex: 0xF3A18C), ink)
    case (.day, false):
      return (Color(hex: 0x8CCBF7), Color(hex: 0xDDF2FF), Color(hex: 0x8FCBB0), ink)
    case (.morning, true):
      return (Color(hex: 0x3A2A55), Color(hex: 0xA85F68), Color(hex: 0x2E2145), light)
    case (.day, true):
      return (Color(hex: 0x16315E), Color(hex: 0x3F76A8), Color(hex: 0x14294A), light)
    case (.evening, _):
      return (Color(hex: 0x33276E), Color(hex: 0xD9768A), Color(hex: 0x2A1F57), light)
    case (.night, _):
      return (Color(hex: 0x0F1538), Color(hex: 0x3D3585), Color(hex: 0x1B1846), light)
    }
  }
}

struct Moment: TimelineEntry {
  let date: Date
  let card: Card
}

struct Moments: TimelineProvider {
  func placeholder(in context: Context) -> Moment { Moment(date: Date(), card: .waiting) }

  func getSnapshot(in context: Context, completion: @escaping (Moment) -> Void) {
    completion(Moment(date: Date(), card: Card.of(Date())))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<Moment>) -> Void) {
    let now = Date()
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: now)
    let changes = (0..<7).flatMap { day in
      ([0] + Hour.begins).compactMap { hour in
        calendar.date(byAdding: .day, value: day, to: today).flatMap {
          calendar.date(bySettingHour: hour, minute: 0, second: 0, of: $0)
        }
      }
    }
    let nextHour = calendar.dateInterval(of: .hour, for: now)?.end ?? now
    let hours = (0..<60).map { nextHour.addingTimeInterval(Double($0) * 3600) }
    completion(
      Timeline(
        entries: Set([now] + hours + changes.filter { $0 > now }).sorted().map { Moment(date: $0, card: Card.of($0)) },
        policy: .atEnd))
  }
}

struct Scenery: View {
  let moment: Moment
  let dark: Bool
  let wide: Bool

  private static let planets: [UInt32] = [
    0xF6E7B4, 0xFFB627, 0x7CC6FE, 0xFF9EBB, 0xFF6B4A, 0xE0A875, 0xB9A7E8,
  ]
  private static let dust: [(CGFloat, CGFloat, CGFloat)] = [
    (0.62, 0.17, 0.8), (0.7, 0.07, 1.3), (0.79, 0.2, 0.9), (0.86, 0.09, 1), (0.94, 0.22, 1.2),
    (0.96, 0.44, 0.8), (0.58, 0.36, 0.7), (0.9, 0.34, 0.7), (0.06, 0.74, 0.9), (0.2, 0.66, 0.7),
  ]

  var body: some View {
    let hour = Hour.of(moment.date)
    let colors = hour.colors(dark: dark)
    let shines = dark || hour == .evening || hour == .night
    let falls = moment.card.falls
    Canvas { canvas, size in
      let (w, h) = (size.width, size.height)
      canvas.fill(
        Path(CGRect(origin: .zero, size: size)),
        with: .linearGradient(
          Gradient(colors: [colors.top, colors.bottom]), startPoint: .zero,
          endPoint: CGPoint(x: w * 0.35, y: h)))
      if shines, falls == nil {
        for (x, y, r) in Self.dust {
          canvas.fill(
            Path(ellipseIn: CGRect(x: x * w - r, y: y * h - r, width: r * 2, height: r * 2)),
            with: .color(.white.opacity(0.75)))
        }
      }
      let heart = Self.heart(size, wide: wide)
      canvas.fill(
        Path(CGRect(origin: .zero, size: size)),
        with: .radialGradient(
          Gradient(colors: [Color(hex: 0xFFE9A8).opacity(shines ? 0.55 : 0.8), .clear]),
          center: heart, startRadius: 0, endRadius: h * 0.55))
      for ring in 0..<(wide ? 7 : 3) {
        let r = wide ? h * (0.34 + CGFloat(ring) * 0.045) : h * (0.42 + CGFloat(ring) * 0.13)
        canvas.stroke(
          Path(ellipseIn: CGRect(x: heart.x - r, y: heart.y - r, width: r * 2, height: r * 2)),
          with: .color(.white.opacity(shines ? 0.2 : 0.5)), lineWidth: 0.8)
        guard wide, ring < moment.card.sky.count else { continue }
        let angle = -moment.card.sky[ring] * .pi / 180
        let at = CGPoint(x: heart.x + r * cos(angle), y: heart.y + r * sin(angle))
        let size: CGFloat = ring < 2 ? 5 : 3.6
        canvas.fill(
          Path(
            ellipseIn: CGRect(
              x: at.x - size, y: at.y - size, width: size * 2, height: size * 2)),
          with: .radialGradient(
            Gradient(colors: [.white, Color(hex: Self.planets[ring])]),
            center: CGPoint(x: at.x - size * 0.4, y: at.y - size * 0.4), startRadius: 0,
            endRadius: size * 1.3))
      }
      let hill = CGRect(x: -w * 0.35, y: h * 0.83, width: w * 1.9, height: h * 0.9)
      canvas.fill(Path(ellipseIn: hill), with: .color(falls == "snow" ? .white : colors.hill))
      guard let falls else { return }
      let color = shines || falls == "snow" ? Color.white : Color(hex: 0x3F7FBF)
      for drop in 0..<(wide ? 44 : 22) {
        let x = CGFloat(drop * 61 % 97) / 97 * w
        let y = CGFloat(drop * 37 % 89) / 89 * h
        let onWords = wide ? x < w * 0.6 : y < h * 0.6 && x < w * 0.88
        if falls == "snow" {
          guard !onWords else { continue }
          let r = 1.2 + CGFloat(drop % 3) * 0.6
          canvas.fill(
            Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
            with: .color(color.opacity(0.85)))
        } else {
          let long = 7 + CGFloat(drop % 3) * 2
          canvas.stroke(
            Path { line in
              line.move(to: CGPoint(x: x, y: y))
              line.addLine(to: CGPoint(x: x - long * 0.25, y: y + long))
            }, with: .color(color.opacity(onWords ? 0.16 : 0.45)), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
        }
      }
    }
  }

  static func heart(_ size: CGSize, wide: Bool) -> CGPoint {
    wide
      ? CGPoint(x: size.width * 0.8, y: size.height * 0.56)
      : CGPoint(x: size.width * 0.72, y: size.height * 0.72)
  }
}

struct PiloView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var scheme
  let moment: Moment

  private var wide: Bool { family != .systemSmall }

  private var pose: String {
    if Hour.of(moment.date) == .night { return "sleep" }
    let opens = moment.card.falls == "rain" || moment.card.falls == "snow"
    return opens ? "umbrella" : moment.card.energy ?? "hello"
  }

  private var icon: String {
    switch moment.card.falls {
    case "rain": return "cloud.rain.fill"
    case "snow": return "cloud.snow.fill"
    case "storm": return "cloud.bolt.rain.fill"
    default: return "moon.stars.fill"
    }
  }

  var body: some View {
    GeometryReader { space in
      let (w, h) = (space.size.width, space.size.height)
      ZStack(alignment: .topLeading) {
        Image(pose).resizable().keepsFace().scaledToFit()
          .frame(width: (wide ? h * 0.72 : w * 0.62) * (pose == "sleep" ? 0.74 : pose == "umbrella" ? 0.94 : 1))
          .position(x: wide ? w * 0.8 : w * (pose == "umbrella" ? 0.7 : 0.73), y: wide ? h * 0.62 : h * 0.74)
          .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: 3) {
          HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 9, weight: .bold))
              .accessibilityHidden(true)
            Text(moment.card.moon).font(.custom("Nunito-ExtraLight", fixedSize: 12)).lineLimit(1)
              .minimumScaleFactor(0.75)
          }
          .opacity(0.85)
          Text(moment.card.title)
            .font(.custom("PiloTitle", fixedSize: wide ? 21 : 18))
            .lineLimit(wide ? 2 : 3)
            .minimumScaleFactor(0.75)
          if wide {
            Text(moment.card.text)
              .font(.custom("Nunito-ExtraLight", fixedSize: 13.5))
              .minimumScaleFactor(0.75)
          }
        }
        .frame(maxWidth: wide ? w * 0.5 : w - 28, alignment: .leading)
        .padding(.leading, 15)
        .padding(.vertical, 13)
      }
      .frame(width: w, height: h)
    }
    .foregroundColor(Hour.of(moment.date).colors(dark: scheme == .dark).text)
    .scene(Scenery(moment: moment, dark: scheme == .dark, wide: wide))
  }
}

extension View {
  @ViewBuilder func scene<S: View>(_ scenery: S) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(for: .widget) { scenery }
    } else {
      background(scenery)
    }
  }
}

extension Image {
  @ViewBuilder func keepsFace() -> some View {
    if #available(iOS 18.0, *) {
      widgetAccentedRenderingMode(.desaturated)
    } else {
      self
    }
  }
}

extension Color {
  init(hex: UInt32) {
    self.init(
      red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255)
  }
}

@main
struct PiloWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "PiloWidget", provider: Moments()) { PiloView(moment: $0) }
      .contentMarginsDisabled()
      .configurationDisplayName("Pilo")
      .description("Burç yorumun her gün ana ekranında.")
      .supportedFamilies([.systemSmall, .systemMedium])
  }
}
