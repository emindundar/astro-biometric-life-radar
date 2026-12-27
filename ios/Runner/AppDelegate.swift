import AVFoundation
import CoreLocation
import CoreMotion
import Flutter
import HealthKit
import UIKit
import WatchConnectivity
import flutter_local_notifications
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    wrist.start()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let replying = UIApplication.shared.beginBackgroundTask()
    DispatchQueue.main.asyncAfter(deadline: .now() + 15) {
      UIApplication.shared.endBackgroundTask(replying)
    }
    super.userNotificationCenter(
      center, didReceive: response, withCompletionHandler: completionHandler)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AstroWidget") else {
      return
    }
    FlutterMethodChannel(name: "astro/widget", binaryMessenger: registrar.messenger())
      .setMethodCallHandler(showOnWidget)
    let shake = FlutterMethodChannel(
      name: "astro/shake", binaryMessenger: registrar.messenger())
    NotificationCenter.default.addObserver(forName: .shook, object: nil, queue: .main) { _ in
      shake.invokeMethod("shook", arguments: nil)
    }
    let wristChannel = FlutterMethodChannel(
      name: "astro/wrist", binaryMessenger: registrar.messenger())
    wristChannel.setMethodCallHandler(wrist.answer)
    wrist.onChange = { wristChannel.invokeMethod("changed", arguments: nil) }
    FlutterEventChannel(name: "astro/compass", binaryMessenger: registrar.messenger())
      .setStreamHandler(compass)
    FlutterMethodChannel(name: "astro/where", binaryMessenger: registrar.messenger())
      .setMethodCallHandler(place.ask)
    FlutterMethodChannel(name: "astro/sleep", binaryMessenger: registrar.messenger())
      .setMethodCallHandler(sleep.answer)
    FlutterMethodChannel(name: "astro/voice", binaryMessenger: registrar.messenger())
      .setMethodCallHandler { [voice] call, result in
        guard call.method == "play", let name = call.arguments as? String else {
          return result(FlutterMethodNotImplemented)
        }
        let played = voice.play(
          name, at: registrar.lookupKey(forAsset: "assets/sounds/\(name).wav"))
        result(played ? nil : FlutterError(code: "no-sound", message: nil, details: nil))
      }
  }

  private let wrist = Wrist()
  private let compass = Compass()
  private let place = Where()
  private let sleep = Sleep()
  private let voice = Voice()

  private func showOnWidget(_ call: FlutterMethodCall, result: FlutterResult) {
    guard call.method == "show" else { return result(FlutterMethodNotImplemented) }
    guard
      let group = Bundle.main.object(forInfoDictionaryKey: "AppGroup") as? String,
      let shared = UserDefaults(suiteName: group)
    else { return result(FlutterError(code: "no-group", message: nil, details: nil)) }
    let card = call.arguments as? [String: String]
    if card != shared.dictionary(forKey: "card") as? [String: String] {
      if let card { shared.set(card, forKey: "card") } else { shared.removeObject(forKey: "card") }
      WidgetCenter.shared.reloadAllTimelines()
    }
    result(nil)
  }
}

private class Wrist: NSObject, WCSessionDelegate {
  var onChange: (() -> Void)?

  private let queue = "wristReplies"

  func start() {
    guard WCSession.isSupported() else { return }
    WCSession.default.delegate = self
    WCSession.default.activate()
  }

  func answer(_ call: FlutterMethodCall, result: FlutterResult) {
    switch call.method {
    case "send":
      do {
        try WCSession.default.updateApplicationContext(call.arguments as? [String: Any] ?? [:])
        result(nil)
      } catch {
        result(FlutterError(code: "no-watch", message: error.localizedDescription, details: nil))
      }
    case "isThere": result(isThere)
    case "replies": result(waiting)
    case "done":
      waiting = Array(waiting.dropFirst(call.arguments as? Int ?? 0))
      result(nil)
    default: result(FlutterMethodNotImplemented)
    }
  }

  private var waiting: [[String: Any]] {
    get { UserDefaults.standard.array(forKey: queue) as? [[String: Any]] ?? [] }
    set { UserDefaults.standard.set(newValue, forKey: queue) }
  }

  private var isThere: Bool {
    WCSession.isSupported() && WCSession.default.activationState == .activated
      && WCSession.default.isWatchAppInstalled
  }

  func session(_ session: WCSession, didReceiveUserInfo reply: [String: Any] = [:]) {
    DispatchQueue.main.sync { waiting.append(reply) }
    DispatchQueue.main.async { self.onChange?() }
  }

  func session(
    _ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?
  ) {
    DispatchQueue.main.async { self.onChange?() }
  }

  func sessionWatchStateDidChange(_ session: WCSession) {
    DispatchQueue.main.async { self.onChange?() }
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) { session.activate() }
}

private class Compass: NSObject, FlutterStreamHandler {
  private let motion = CMMotionManager()

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    let frame = CMAttitudeReferenceFrame.xMagneticNorthZVertical
    guard motion.isDeviceMotionAvailable,
      CMMotionManager.availableAttitudeReferenceFrames().contains(frame)
    else { return FlutterError(code: "no-compass", message: nil, details: nil) }
    motion.deviceMotionUpdateInterval = 1.0 / 60
    motion.showsDeviceMovementDisplay = true
    motion.startDeviceMotionUpdates(using: frame, to: .main) { data, error in
      guard let data else {
        if error != nil { events(FlutterError(code: "no-compass", message: nil, details: nil)) }
        return
      }
      let (down, field) = (data.gravity, data.magneticField.field)
      let trust: Double
      switch data.magneticField.accuracy {
      case .uncalibrated: trust = 0
      case .low: trust = 1
      default: trust = 2
      }
      events([-down.x, -down.y, -down.z, field.x, field.y, field.z, trust])
    }
    UIApplication.shared.isIdleTimerDisabled = true
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    motion.stopDeviceMotionUpdates()
    UIApplication.shared.isIdleTimerDisabled = false
    return nil
  }
}

private class Where: NSObject, CLLocationManagerDelegate {
  private let places = CLLocationManager()
  private var waiting: FlutterResult?

  override init() {
    super.init()
    places.desiredAccuracy = kCLLocationAccuracyReduced
    places.delegate = self
  }

  func ask(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "once": answer(FlutterError(code: "unknown", message: nil, details: nil))
    case "quiet":
      guard waiting == nil else {
        return result(FlutterError(code: "busy", message: nil, details: nil))
      }
      guard
        [.authorizedWhenInUse, .authorizedAlways].contains(places.authorizationStatus)
      else { return result(FlutterError(code: "denied", message: nil, details: nil)) }
    default: return result(FlutterMethodNotImplemented)
    }
    waiting = result
    look()
  }

  private func look() {
    guard waiting != nil else { return }
    switch places.authorizationStatus {
    case .notDetermined: places.requestWhenInUseAuthorization()
    case .authorizedWhenInUse, .authorizedAlways: places.requestLocation()
    default: answer(FlutterError(code: "denied", message: nil, details: nil))
    }
  }

  private func answer(_ value: Any) {
    waiting?(value)
    waiting = nil
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    if manager.authorizationStatus != .notDetermined { look() }
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let spot = locations.last?.coordinate else { return }
    answer([spot.latitude, spot.longitude])
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    answer(FlutterError(code: "unknown", message: nil, details: nil))
  }
}

private class Sleep {
  private let store = HKHealthStore()
  private let kind = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

  func answer(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "available": result(HKHealthStore.isHealthDataAvailable())
    case "allowed":
      store.getRequestStatusForAuthorization(toShare: [], read: [kind]) { status, _ in
        DispatchQueue.main.async { result(status == .unnecessary) }
      }
    case "ask":
      store.requestAuthorization(toShare: nil, read: [kind]) { done, _ in
        DispatchQueue.main.async { result(done) }
      }
    case "read":
      guard let from = call.arguments as? Int else {
        return result(FlutterError(code: "no-date", message: nil, details: nil))
      }
      read(since: Date(timeIntervalSince1970: Double(from) / 1000), result: result)
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func read(since from: Date, result: @escaping FlutterResult) {
    let awake = [
      HKCategoryValueSleepAnalysis.inBed.rawValue, HKCategoryValueSleepAnalysis.awake.rawValue,
    ]
    let query = HKSampleQuery(
      sampleType: kind,
      predicate: HKQuery.predicateForSamples(withStart: from, end: nil),
      limit: HKObjectQueryNoLimit,
      sortDescriptors: nil
    ) { _, samples, error in
      let spans: [[Any]] = (samples as? [HKCategorySample] ?? [])
        .filter { !awake.contains($0.value) }
        .map { night in
          [night.startDate, night.endDate].map { Int($0.timeIntervalSince1970 * 1000) }
            + [night.sourceRevision.source.bundleIdentifier]
        }
      DispatchQueue.main.async {
        result(error == nil ? spans : FlutterError(code: "unknown", message: nil, details: nil))
      }
    }
    store.execute(query)
  }
}

private class Voice {
  private var loaded: [String: AVAudioPlayer] = [:]

  init() {
    try? AVAudioSession.sharedInstance().setCategory(.ambient)
  }

  func play(_ name: String, at key: String) -> Bool {
    if loaded[name] == nil, let url = Bundle.main.url(forResource: key, withExtension: nil) {
      loaded[name] = try? AVAudioPlayer(contentsOf: url)
    }
    guard let player = loaded[name] else { return false }
    player.currentTime = 0
    return player.play()
  }
}

extension Notification.Name {
  fileprivate static let shook = Notification.Name("shook")
}

extension UIWindow {
  open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
    super.motionEnded(motion, with: event)
    if motion == .motionShake { NotificationCenter.default.post(name: .shook, object: nil) }
  }
}
