import AppTrackingTransparency
import Flutter
import UIKit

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
    // A compilação SwiftPM do permission_handler pode omitir o suporte a ATT.
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SaveEasyTracking") else { return }
    let channel = FlutterMethodChannel(name: "br.com.saveeasy.app/tracking",
                                       binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "authorize" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard UIApplication.shared.applicationState == .active else {
        result(false)
        return
      }
      let current = ATTrackingManager.trackingAuthorizationStatus
      guard current == .notDetermined else {
        result(current == .authorized)
        return
      }
      ATTrackingManager.requestTrackingAuthorization { status in
        DispatchQueue.main.async { result(status == .authorized) }
      }
    }
  }
}
