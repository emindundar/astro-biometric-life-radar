import SwiftUI
import WidgetKit

/// The finished card of one day, written by the app (lib/src/core/home_widget.dart).
struct Card {
  let energy: String
  let title: String
  let text: String

  /// Nil until the card of [day] is answered.
  static func of(_ day: Date) -> Card? {
    guard
      let group = Bundle.main.object(forInfoDictionaryKey: "AppGroup") as? String,
      let saved = UserDefaults(suiteName: group)?.dictionary(forKey: "card") as? [String: String],
      let energy = saved["energy"], let title = saved["title"], let text = saved["text"]
    else { return nil }
    let format = DateFormatter()
    format.locale = Locale(identifier: "en_US_POSIX")
    format.calendar = Calendar(identifier: .gregorian)
    format.dateFormat = "yyyy-MM-dd"
    return saved["day"] == format.string(from: day) ? Card(energy: energy, title: title, text: text) : nil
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

  /// Now, and midnight: then a new card waits. The app reloads it in between.
  func getTimeline(in context: Context, completion: @escaping (Timeline<Moment>) -> Void) {
    let now = Date()
    let calendar = Calendar.current
    let midnight = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: now)!)
    completion(
      Timeline(
        entries: [Moment(date: now, card: Card.of(now)), Moment(date: midnight, card: nil)],
        policy: .atEnd))
  }
}

struct PiloView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var scheme
  let moment: Moment

  private var isNight: Bool { scheme == .dark }
  private var title: String { moment.card?.title ?? "Bugünün kartı hazır" }
  private var text: String { moment.card?.text ?? "Bugün enerjin nasıl? 20 saniyede seç." }

  /// The same backgrounds as lib/src/ui/mood.dart.
  private var sky: Color {
    switch moment.card?.energy {
    case "low": return Color(hex: isNight ? 0x2A2148 : 0xCECCF4)
    case "mid": return Color(hex: isNight ? 0x0A3438 : 0xB0E1D0)
    case "high": return Color(hex: isNight ? 0x3E1F32 : 0xF9CBB8)
    default: return Color(hex: isNight ? 0x1F294B : 0xAAD8F7)
    }
  }

  private var pilo: some View {
    Image(moment.card?.energy ?? "hello").resizable().scaledToFit().accessibilityHidden(true)
  }

  private var heading: some View {
    // The files are bold cuts that kept the names of the fonts they were cut from.
    Text(title).font(.custom("Baloo2-Regular", size: 20, relativeTo: .headline))
  }

  var body: some View {
    Group {
      if family == .systemSmall {
        VStack(spacing: 2) {
          pilo
          heading.multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
        }
      } else {
        HStack(spacing: 12) {
          pilo.frame(maxWidth: 130)
          VStack(alignment: .leading, spacing: 2) {
            heading.lineLimit(1).minimumScaleFactor(0.7)
            Text(text)
              .font(.custom("Nunito-ExtraLight", size: 16, relativeTo: .subheadline))
              .minimumScaleFactor(0.75)
          }
          Spacer(minLength: 0)
        }
      }
    }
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
      .description("Günün kartı ana ekranında.")
      .supportedFamilies([.systemSmall, .systemMedium])
  }
}
