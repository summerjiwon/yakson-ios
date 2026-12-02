import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let vision = FlutterMethodChannel(name: "boogi/vision", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    vision.setMethodCallHandler { call, result in
      guard call.method == "read", let path = call.arguments as? String else { result(FlutterMethodNotImplemented); return }
      DispatchQueue.global(qos: .userInitiated).async {
        do {
          let request = VNRecognizeTextRequest()
          request.recognitionLevel = .accurate
          request.recognitionLanguages = ["ko-KR", "en-US"]
          try VNImageRequestHandler(url: URL(fileURLWithPath: path)).perform([request])
          let text = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
          DispatchQueue.main.async { result(text) }
        } catch { DispatchQueue.main.async { result(FlutterError(code: "vision", message: "인식할 수 없어요", details: nil)) } }
      }
    }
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
