import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Fallback keeps the map working if the xcconfig variable did not expand.
    GMSServices.provideAPIKey(mapsApiKey() ?? "AIzaSyBNbtGxMZEXK2a1UQ-7f7nW9K9Uxor1peo")
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "rush/maps_config",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "get" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result([
        "apiKey": self?.mapsApiKey() ?? "AIzaSyBNbtGxMZEXK2a1UQ-7f7nW9K9Uxor1peo",
      ])
    }
  }

  private func mapsApiKey() -> String? {
    guard let key = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String else {
      return nil
    }
    let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty || trimmed.hasPrefix("$") {
      return nil
    }
    return trimmed
  }
}
