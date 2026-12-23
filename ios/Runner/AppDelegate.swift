import CoreMotion
import Flutter
import UIKit
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AstroWidget") else {
      return
    }
    FlutterMethodChannel(name: "astro/widget", binaryMessenger: registrar.messenger())
      .setMethodCallHandler(showOnWidget)
    FlutterEventChannel(name: "astro/compass", binaryMessenger: registrar.messenger())
      .setStreamHandler(compass)
  }

  private let compass = Compass()

  /// The card of today, or nil. The widget reads it from the shared group.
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

/// How the phone is held: the way up and the magnet, both seen from the phone.
/// Needs no permission: the place on earth is not asked.
private class Compass: NSObject, FlutterStreamHandler {
  private let motion = CMMotionManager()

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    // This frame of reference makes the phone calibrate the magnet.
    let frame = CMAttitudeReferenceFrame.xMagneticNorthZVertical
    guard motion.isDeviceMotionAvailable,
      CMMotionManager.availableAttitudeReferenceFrames().contains(frame)
    else { return FlutterError(code: "no-compass", message: nil, details: nil) }
    motion.deviceMotionUpdateInterval = 1.0 / 30
    motion.showsDeviceMovementDisplay = true
    motion.startDeviceMotionUpdates(using: frame, to: .main) { data, error in
      guard let data else {
        if error != nil { events(FlutterError(code: "no-compass", message: nil, details: nil)) }
        return
      }
      let (down, field) = (data.gravity, data.magneticField.field)
      // 0: not to be trusted, 1: poor, 2: good.
      let trust: Double
      switch data.magneticField.accuracy {
      case .uncalibrated: trust = 0
      case .low: trust = 1
      default: trust = 2
      }
      events([-down.x, -down.y, -down.z, field.x, field.y, field.z, trust])
    }
    // Nobody touches the screen while holding it up.
    UIApplication.shared.isIdleTimerDisabled = true
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    motion.stopDeviceMotionUpdates()
    UIApplication.shared.isIdleTimerDisabled = false
    return nil
  }
}
