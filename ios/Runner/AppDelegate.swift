import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Shows 부기's dose notifications even while the app is open.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let phone = FlutterMethodChannel(
      name: "yaksoncare/phone", binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    phone.setMethodCallHandler { call, result in
      guard call.method == "openDialer" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let number = call.arguments as? String,
        number == "119" || number.range(of: #"^\+?[0-9]{7,15}$"#, options: .regularExpression) != nil,
        let url = URL(string: "tel:\(number)")
      else {
        result(false)
        return
      }
      UIApplication.shared.open(url, options: [:]) { opened in
        result(opened)
      }
    }
  }
}
