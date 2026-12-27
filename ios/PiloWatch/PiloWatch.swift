import SwiftUI
import WatchConnectivity
import WatchKit
import WidgetKit

@main
struct PiloWatch: App {
  @StateObject private var phone = Phone()

  var body: some Scene {
    WindowGroup { TodayView().environmentObject(phone) }
  }
}

final class Phone: NSObject, ObservableObject, WCSessionDelegate {
  @Published private(set) var memory = Memory.load()

  override init() {
    super.init()
    WCSession.default.delegate = self
    WCSession.default.activate()
  }

  func pick(_ energy: String, on day: Day) {
    keep(Answer(day: day.day, energy: energy, at: Self.now))
  }

  func answer(_ matched: Bool, on day: Day) {
    guard let energy = memory.energy(day) else { return }
    keep(
      Answer(
        day: day.day, energy: energy, matched: matched,
        advice: matched ? memory.advice(day) : nil, at: Self.now))
  }

  private static var now: Int { Int(Date().timeIntervalSince1970 * 1000) }

  private func keep(_ answer: Answer) {
    guard let owner = memory.packet?.owner else { return }
    memory.answers[answer.day] = answer
    memory.save()
    if WCSession.default.activationState == .activated {
      WCSession.default.transferUserInfo(answer.reply(to: owner))
    }
  }

  private func sendAgain() {
    guard let owner = memory.packet?.owner else { return }
    let going = WCSession.default.outstandingUserInfoTransfers.compactMap {
      $0.userInfo["at"] as? Int
    }
    for answer in memory.answers.values where !going.contains(answer.at) {
      WCSession.default.transferUserInfo(answer.reply(to: owner))
    }
  }

  private func take(_ context: [String: Any]) {
    let packet: Packet?
    if context.isEmpty {
      packet = nil
    } else {
      do {
        packet = try JSONDecoder().decode(
          Packet.self, from: JSONSerialization.data(withJSONObject: context))
      } catch {
        return NSLog("packet: %@", String(describing: error))
      }
    }
    if packet == nil { WCSession.default.outstandingUserInfoTransfers.forEach { $0.cancel() } }
    guard packet != memory.packet else { return }
    memory.take(packet)
    memory.save()
    WidgetCenter.shared.reloadAllTimelines()
  }

  func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) {
    DispatchQueue.main.async { self.take(context) }
  }

  func session(
    _ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?
  ) {
    guard state == .activated else { return }
    let context = session.receivedApplicationContext
    DispatchQueue.main.async {
      if !context.isEmpty { self.take(context) }
      self.sendAgain()
    }
  }
}
