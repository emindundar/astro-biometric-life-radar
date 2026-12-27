import Foundation

func day(_ key: String, _ energy: String? = nil, _ matched: Bool? = nil) -> Day {
  Day(
    day: key, title: "t", moon: "Ay Boğa'da", lit: 0.5, grows: true, topic: "Yuva",
    advices: ["a", "b", "c"], energy: energy, matched: matched)
}
func packet(_ days: [Day], owner: String = "o") -> Packet {
  Packet(owner: owner, headlines: ["A", "B", "C"], days: days)
}
func mine(_ energy: String, _ matched: Bool? = nil, on key: String = "2026-12-28") -> Answer {
  Answer(day: key, energy: energy, matched: matched, advice: nil, at: 1)
}

@main struct Check {
  static func main() {
    let key = "2026-12-28"
    var memory = Memory()
    memory.take(packet([day(key)]))
    memory.answers[key] = mine("low", true)
    precondition(memory.advice(day(key)) == "a" && memory.headline(day(key)) == "A")

    memory.take(packet([day(key)]))
    precondition(memory.answers[key] != nil, "an answer still on its way stays")
    memory.take(packet([day(key, "high")]))
    precondition(memory.energy(day(key, "high")) == "low", "an answer beats a half card")
    memory.take(packet([day(key, "high", false)]))
    precondition(memory.answers.isEmpty, "the phone decides between two answers")

    memory.answers[key] = mine("low")
    precondition(memory.matched(day(key, "mid", true)) == nil)
    memory.take(packet([day(key, "mid")]))
    precondition(memory.answers.isEmpty, "the phone decides between two half cards")

    memory.answers[key] = mine("low", true)
    memory.take(packet([day(key)], owner: "new"))
    precondition(memory.answers.isEmpty, "another owner starts clean")
    memory.answers[key] = mine("low", true)
    memory.take(packet([day("2026-12-29")], owner: "new"))
    precondition(memory.answers.isEmpty, "an old day is let go")
    memory.take(nil)
    precondition(memory == Memory(), "deleting empties the watch")

    let reply = mine("mid", false).reply(to: "o")
    precondition(reply["matched"] as? Bool == false && reply["advice"] == nil)
    let noon = Calendar(identifier: .gregorian).date(
      from: DateComponents(year: 2026, month: 1, day: 5, hour: 12))!
    precondition(Memory.key(noon) == "2026-01-05")
    print("watch ok")
  }
}
