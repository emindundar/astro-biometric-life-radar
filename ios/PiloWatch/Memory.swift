import Foundation

struct Day: Codable, Equatable {
  let day: String
  let title: String
  let moon: String
  let lit: Double
  let grows: Bool
  let topic: String
  let advices: [String]
  let energy: String?
  let matched: Bool?
}

struct Packet: Codable, Equatable {
  let owner: String
  let headlines: [String]
  let days: [Day]
}

struct Answer: Codable, Equatable {
  let day: String
  let energy: String
  var matched: Bool?
  var advice: String?
  let at: Int

  func reply(to owner: String) -> [String: Any] {
    var reply: [String: Any] = ["owner": owner, "day": day, "energy": energy, "at": at]
    if let matched { reply["matched"] = matched }
    if let advice { reply["advice"] = advice }
    return reply
  }
}

struct Memory: Codable, Equatable {
  static let energies = ["low", "mid", "high"]

  var packet: Packet?
  var answers: [String: Answer] = [:]

  mutating func take(_ new: Packet?) {
    if new?.owner != packet?.owner { answers = [:] }
    packet = new
    for day in new?.days ?? [] {
      guard let mine = answers[day.day] else { continue }
      if day.matched != nil || day.energy != nil && mine.matched == nil { answers[day.day] = nil }
    }
    if let first = new?.days.first?.day { answers = answers.filter { $0.key >= first } }
  }

  func day(_ date: Date) -> Day? {
    let key = Memory.key(date)
    return packet?.days.first { $0.day == key }
  }

  func energy(_ day: Day) -> String? { answers[day.day]?.energy ?? day.energy }

  func matched(_ day: Day) -> Bool? {
    answers[day.day].map(\.matched) ?? day.matched
  }

  func advice(_ day: Day) -> String? {
    guard let energy = energy(day), let place = Memory.energies.firstIndex(of: energy),
      day.advices.indices.contains(place)
    else { return nil }
    return day.advices[place]
  }

  func headline(_ day: Day) -> String? {
    guard let energy = energy(day), let place = Memory.energies.firstIndex(of: energy),
      let headlines = packet?.headlines, headlines.indices.contains(place)
    else { return nil }
    return headlines[place]
  }

  static func key(_ date: Date) -> String {
    let format = DateFormatter()
    format.locale = Locale(identifier: "en_US_POSIX")
    format.calendar = Calendar(identifier: .gregorian)
    format.dateFormat = "yyyy-MM-dd"
    return format.string(from: date)
  }

  private static var shelf: UserDefaults? {
    (Bundle.main.object(forInfoDictionaryKey: "AppGroup") as? String).flatMap {
      UserDefaults(suiteName: $0)
    }
  }

  static func load() -> Memory {
    shelf?.data(forKey: "memory").flatMap { try? JSONDecoder().decode(Memory.self, from: $0) }
      ?? Memory()
  }

  func save() {
    if self == Memory() { return Memory.shelf?.removeObject(forKey: "memory") ?? () }
    if let data = try? JSONEncoder().encode(self) { Memory.shelf?.set(data, forKey: "memory") }
  }
}
