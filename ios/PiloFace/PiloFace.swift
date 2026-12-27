import SwiftUI
import WidgetKit

struct Night: TimelineEntry {
  let date: Date
  let day: Day?
}

struct Nights: TimelineProvider {
  func placeholder(in context: Context) -> Night { Night(date: Date(), day: nil) }

  func getSnapshot(in context: Context, completion: @escaping (Night) -> Void) {
    completion(Night(date: Date(), day: Memory.load().day(Date())))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<Night>) -> Void) {
    let memory = Memory.load()
    let today = Calendar.current.startOfDay(for: Date())
    let nights = (0...14).compactMap { ahead in
      Calendar.current.date(byAdding: .day, value: ahead, to: today)
    }.map { Night(date: $0, day: memory.day($0)) }
    completion(Timeline(entries: nights, policy: .atEnd))
  }
}

struct MoonFace: View {
  let day: Day?

  var body: some View {
    Canvas { canvas, size in
      let side = min(size.width, size.height)
      let disc = CGRect(
        x: (size.width - side) / 2, y: (size.height - side) / 2, width: side, height: side)
      canvas.fill(Path(ellipseIn: disc), with: .color(.white.opacity(0.22)))
      guard let day else { return }
      if day.lit > 0.995 { return canvas.fill(Path(ellipseIn: disc), with: .color(.moonlight)) }
      canvas.fill(Self.light(disc, lit: day.lit, grows: day.grows), with: .color(.moonlight))
    }
    .widgetAccentable()
    .accessibilityHidden(true)
  }

  static func light(_ disc: CGRect, lit: Double, grows: Bool) -> Path {
    let (r, x, y) = (disc.width / 2, disc.midX, disc.midY)
    let side: Double = grows ? 1 : -1
    var path = Path()
    for step in 0...80 {
      let isLimb = step <= 40
      let angle = -Double.pi / 2 + Double(isLimb ? step : 80 - step) / 40 * .pi
      let wide = isLimb ? 1 : 1 - 2 * lit
      let point = CGPoint(x: x + side * r * wide * cos(angle), y: y + r * sin(angle))
      if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
    }
    path.closeSubpath()
    return path
  }
}

struct FaceView: View {
  @Environment(\.widgetFamily) private var family
  let night: Night

  private var moon: String { night.day?.moon ?? "Astro'yu aç" }

  var body: some View {
    Group {
      switch family {
      case .accessoryInline: Text(moon)
      case .accessoryCorner: MoonFace(day: night.day).widgetLabel(moon)
      case .accessoryRectangular:
        HStack(spacing: 8) {
          MoonFace(day: night.day).frame(width: 34)
          VStack(alignment: .leading, spacing: 1) {
            Text(moon).font(.system(size: 13, weight: .semibold)).opacity(0.8).lineLimit(1)
            Text(night.day?.title ?? "Telefonunda hazırlanıyor").font(
              .custom("PiloTitle", size: 16)
            )
            .lineLimit(2).minimumScaleFactor(0.7)
          }
          Spacer(minLength: 0)
        }
      default: MoonFace(day: night.day).padding(3)
      }
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel([moon, night.day?.title].compactMap { $0 }.joined(separator: ". "))
    .containerBackground(for: .widget) { Color.clear }
  }
}

extension Color {
  static let moonlight = Color(red: 1, green: 0.95, blue: 0.8)
}

@main
struct PiloFace: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "PiloFace", provider: Nights()) { FaceView(night: $0) }
      .configurationDisplayName("Ay")
      .description("Ay'ın bugünkü yüzü ve burcu.")
      .supportedFamilies([
        .accessoryCircular, .accessoryCorner, .accessoryInline, .accessoryRectangular,
      ])
  }
}
