import AVFAudio
import Flutter
import UIKit
import UserNotifications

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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "VocalartMaestroVoice") {
      let voice = AVSpeechSynthesizer()
      voice.usesApplicationAudioSession = false
      let channel = FlutterMethodChannel(
        name: "vocalart/maestro_voice", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "announce":
          if let args = call.arguments as? [String: String],
             let text = args["text"], let language = args["language"],
             let speaker = AVSpeechSynthesisVoice(language: language) {
            let line = AVSpeechUtterance(string: text)
            line.voice = speaker
            voice.stopSpeaking(at: .immediate)
            voice.speak(line)
          }
        case "stop": voice.stopSpeaking(at: .immediate)
        default: result(FlutterMethodNotImplemented); return
        }
        result(nil)
      }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "VocalartAudioCodec") {
      AudioCodec.register(with: registrar)
    }
    // The guided warm-ups keep the screen on while they run.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "VocalartKeepAwake") {
      let channel = FlutterMethodChannel(
        name: "vocalart/keep_awake", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        guard call.method == "set", let on = call.arguments as? Bool else {
          result(FlutterMethodNotImplemented)
          return
        }
        UIApplication.shared.isIdleTimerDisabled = on
        result(nil)
      }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "VocalartReviewPilotStorage") {
      let channel = FlutterMethodChannel(
        name: "vocalart/review_pilot_storage", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        let folder: String
        switch call.method {
        case "getPrivateDirectory": folder = "review_pilot_v1"
        // Kept melody-echo takes (P3): on this device only, out of backups.
        case "getKeptTakesDirectory": folder = "kept_takes_v1"
        default:
          result(FlutterMethodNotImplemented)
          return
        }
        do {
          result(try Self.privateDirectory(folder).path)
        } catch {
          result(FlutterError(
            code: "pilot_storage_unavailable",
            message: "Private pilot storage unavailable", details: nil))
        }
      }
    }
  }

  private static func privateDirectory(_ name: String) throws -> URL {
    let manager = FileManager.default
    let support = try manager.url(
      for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
    var directory = support.appendingPathComponent(name, isDirectory: true)
    try manager.createDirectory(at: directory, withIntermediateDirectories: true)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try directory.setResourceValues(values)
    directory.removeAllCachedResourceValues()
    guard try directory.resourceValues(forKeys: [.isExcludedFromBackupKey])
      .isExcludedFromBackup == true else {
      throw CocoaError(.fileWriteUnknown)
    }
    return directory
  }
}
