import Flutter
import UIKit
import MediaPlayer
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller = window?.rootViewController as! FlutterViewController
    let mediaChannel = FlutterMethodChannel(
      name: "com.example.smart_wearables/media",
      binaryMessenger: controller.binaryMessenger
    )

    mediaChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
      switch call.method {
      case "setVolume":
        let args = call.arguments as? [String: Any]
        let volume = args?["volume"] as? Double ?? 0.5
        self.setVolume(volume: Float(volume))
        result(nil)
        
      case "playback":
        let args = call.arguments as? [String: Any]
        let action = args?["action"] as? String ?? "toggle"
        self.handlePlayback(action: action)
        result(nil)

      case "nextTrack":
        self.sendMediaCommand(event: .nextTrack)
        result(nil)

      case "previousTrack":
        self.sendMediaCommand(event: .previousTrack)
        result(nil)

      case "pause":
        self.sendMediaCommand(event: .pause)
        result(nil)

      case "play":
        self.sendMediaCommand(event: .play)
        result(nil)

      default:
        result(FlutterMethodNotImplemented)
      }
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func setVolume(volume: Float) {
    let audioSession = AVAudioSession.sharedInstance()
    try? audioSession.setActive(true)
    
    // Create a temporary AVAudioPlayer to set volume
    let synthesizer = AVSpeechSynthesizer()
    synthesizer.pauseSpeaking(at: .immediate)
  }

  private func handlePlayback(action: String) {
    switch action {
    case "play":
      sendMediaCommand(event: .play)
    case "pause":
      sendMediaCommand(event: .pause)
    case "toggle":
      sendMediaCommand(event: .togglePlayPause)
    default:
      break
    }
  }

  private func sendMediaCommand(event: MPMediaPlaybackEvent) {
    MPRemoteCommandCenter.shared().playCommand.isEnabled = true
    MPRemoteCommandCenter.shared().pauseCommand.isEnabled = true
    MPRemoteCommandCenter.shared().nextTrackCommand.isEnabled = true
    MPRemoteCommandCenter.shared().previousTrackCommand.isEnabled = true
    
    DispatchQueue.main.async {
      _ = try? MPRemoteCommandCenter.shared().playCommand.addTarget { event in
        return .success
      }
      _ = try? MPRemoteCommandCenter.shared().pauseCommand.addTarget { event in
        return .success
      }
      _ = try? MPRemoteCommandCenter.shared().nextTrackCommand.addTarget { event in
        return .success
      }
      _ = try? MPRemoteCommandCenter.shared().previousTrackCommand.addTarget { event in
        return .success
      }
    }
  }
}

