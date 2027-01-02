import Flutter
import UIKit
import UserNotifications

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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "EveningReminder") {
      EveningReminder.register(with: registrar)
    }
  }
}

/// The one notice of the popcorn bucket, at eight in the evening. The phone
/// keeps it, so it comes whether the app is open or not. The app plans it
/// again whenever the streak changes (`evening_reminder_app.dart`).
final class EveningReminder: NSObject, FlutterPlugin {
  private static let id = "popcorn"

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "bfilm/evening_reminder", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(EveningReminder(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let center = UNUserNotificationCenter.current()
    switch call.method {
    case "allow":
      center.requestAuthorization(options: [.alert, .sound]) { allowed, _ in
        DispatchQueue.main.async { result(allowed) }
      }
    case "plan":
      guard let details = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      let content = UNMutableNotificationContent()
      content.title = details["title"] as? String ?? ""
      content.body = details["body"] as? String ?? ""
      content.sound = .default
      var moment = DateComponents()
      moment.year = details["year"] as? Int
      moment.month = details["month"] as? Int
      moment.day = details["day"] as? Int
      moment.hour = details["hour"] as? Int
      moment.minute = details["minute"] as? Int
      let trigger = UNCalendarNotificationTrigger(dateMatching: moment, repeats: false)
      // The same name takes the place of the one before.
      center.add(UNNotificationRequest(identifier: Self.id, content: content, trigger: trigger)) { _ in
        DispatchQueue.main.async { result(nil) }
      }
    case "cancel":
      center.removePendingNotificationRequests(withIdentifiers: [Self.id])
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
