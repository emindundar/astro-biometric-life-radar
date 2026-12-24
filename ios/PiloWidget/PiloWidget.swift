import SwiftUI
import WidgetKit

struct Card {
  let title: String
  let text: String
  let energy: String?
  let advice: String?

  static func of(_ day: Date) -> Card? {
    let format = DateFormatter()
    format.locale = Locale(identifier: "en_US_POSIX")
    format.calendar = Calendar(identifier: .gregorian)
    format.dateFormat = "yyyy-MM-dd"
    let key = format.string(from: day)
    guard
      let group = Bundle.main.object(forInfoDictionaryKey: "AppGroup") as? String,
      let saved = UserDefaults(suiteName: group)?.dictionary(forKey: "card") as? [String: String],
      let title = saved["title \(key)"], let text = saved["text \(key)"]
    else { return nil }
    let answered = saved["day"] == key
    return Card(
      title: title, text: text, energy: answered ? saved["energy"] : nil,
      advice: answered ? saved["advice"] : nil)
  }
}

struct Moment: TimelineEntry {
  let date: Date
  let card: Card?
}

struct Moments: TimelineProvider {
  func placeholder(in context: Context) -> Moment { Moment(date: Date(), card: nil) }

  func getSnapshot(in context: Context, completion: @escaping (Moment) -> Void) {
    completion(Moment(date: Date(), card: Card.of(Date())))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<Moment>) -> Void) {
    let now = Date()
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: now)
    let mornings = (1..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    completion(
      Timeline(
        entries: ([now] + mornings).map { Moment(date: $0, card: Card.of($0)) }, policy: .atEnd))
  }
}

struct PiloView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var scheme
  @Environment(\.dynamicTypeSize) private var size
  let moment: Moment

  private var isNight: Bool { scheme == .dark }
  private var title: String { moment.card?.title ?? "Burç yorumun hazır" }
  private var text: String { moment.card?.text ?? "Gökyüzü bugün sana ne diyor? Dokun, bakalım." }

  private var sky: Color {
    switch moment.card?.energy {
    case "low": return Color(hex: isNight ? 0x2A2148 : 0xCECCF4)
    case "mid": return Color(hex: isNight ? 0x0A3438 : 0xB0E1D0)
    case "high": return Color(hex: isNight ? 0x3E1F32 : 0xF9CBB8)
    default: return Color(hex: isNight ? 0x1F294B : 0xAAD8F7)
    }
  }

  private var pilo: some View {
    Image(moment.card?.energy ?? "hello").resizable().keepsFace().scaledToFit()
      .accessibilityHidden(true)
  }

  private var heading: some View {
    Text(title).font(.custom("Baloo2-Regular", size: 20, relativeTo: .headline))
  }

  private func words(_ text: String) -> some View {
    Text(text)
      .font(.custom("Nunito-ExtraLight", size: 16, relativeTo: .subheadline))
      .minimumScaleFactor(0.6)
  }

  var body: some View {
    Group {
      if family == .systemSmall {
        VStack(spacing: 2) {
          pilo
          heading.multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
        }
      } else if family == .systemLarge {
        VStack(spacing: 8) {
          pilo
          heading.multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
          words(text).multilineTextAlignment(.center)
          words(moment.card?.advice ?? "Bugün enerjin nasıl? 20 saniyede seç.")
            .multilineTextAlignment(.center)
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(
              RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(isNight ? 0.1 : 0.6)))
        }
      } else {
        HStack(spacing: 12) {
          pilo.frame(maxWidth: size > .large ? 90 : 130)
          VStack(alignment: .leading, spacing: 2) {
            heading.lineLimit(2).minimumScaleFactor(0.7)
            words(text)
          }
          Spacer(minLength: 0)
        }
      }
    }
    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    .foregroundColor(Color(hex: isNight ? 0xEFECFA : 0x2B2140))
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(over: sky)
  }
}

extension View {
  @ViewBuilder func background(over color: Color) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(color, for: .widget)
    } else {
      padding(14).background(color)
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
      .configurationDisplayName("Pilo")
      .description("Burç yorumun her gün ana ekranında.")
      .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}
