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
    motion.startDeviceMotionUpdates(using: frame, to: .main) { data, _ in
      guard let data, data.magneticField.accuracy != .uncalibrated else { return }
      let (down, field) = (data.gravity, data.magneticField.field)
      events([-down.x, -down.y, -down.z, field.x, field.y, field.z])
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    motion.stopDeviceMotionUpdates()
    return nil
  }
}
