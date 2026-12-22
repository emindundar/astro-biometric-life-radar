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
  }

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
