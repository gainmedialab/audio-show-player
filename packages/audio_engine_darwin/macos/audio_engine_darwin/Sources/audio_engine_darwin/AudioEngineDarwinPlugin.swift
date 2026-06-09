import Cocoa
import FlutterMacOS

public class AudioEngineDarwinPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private let manager = AudioEngineManager.shared
  private var eventSink: FlutterEventSink?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "audio_engine_darwin",
      binaryMessenger: registrar.messenger
    )
    let eventChannel = FlutterEventChannel(
      name: "audio_engine_darwin/events",
      binaryMessenger: registrar.messenger
    )
    let instance = AudioEngineDarwinPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
    eventChannel.setStreamHandler(instance)
    instance.manager.onEvent = { event in
      instance.eventSink?(event)
    }
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getDurationMs":
      guard let args = call.arguments as? [String: Any],
            let uri = args["uri"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: nil, details: nil))
        return
      }
      let bookmark = args["bookmark"] as? String
      result(manager.getDurationMs(uri: uri, bookmark: bookmark))

    case "createBookmark":
      guard let args = call.arguments as? [String: Any],
            let uri = args["uri"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: nil, details: nil))
        return
      }
      result(manager.createBookmark(uri: uri))

    case "generateWaveformPeaks":
      guard let args = call.arguments as? [String: Any],
            let uri = args["uri"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: nil, details: nil))
        return
      }
      let bookmark = args["bookmark"] as? String
      let pointCount = args["pointCount"] as? Int ?? 2000
      let peaks = manager.generateWaveformPeaks(
        uri: uri,
        bookmark: bookmark,
        pointCount: pointCount
      )
      result(peaks)

    case "play", "armNext":
      guard let args = call.arguments as? [String: Any],
            let uri = args["uri"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: nil, details: nil))
        return
      }
      let config = AudioEngineManager.PlaybackConfig(
        uri: uri,
        bookmark: args["bookmark"] as? String,
        cueInMs: args["cueInMs"] as? Double ?? 0,
        cueOutMs: args["cueOutMs"] as? Double ?? 0,
        fadeInMs: args["fadeInMs"] as? Double ?? 0,
        fadeOutMs: args["fadeOutMs"] as? Double ?? 0,
        volume: args["volume"] as? Double ?? 1.0,
        loopCueRegion: args["loopCueRegion"] as? Bool ?? false,
        crossfadeMs: args["crossfadeMs"] as? Double ?? 0,
        gapMs: args["gapMs"] as? Double ?? 0
      )
      if call.method == "play" {
        manager.play(config: config)
      } else {
        manager.armNext(config: config)
      }
      result(nil)

    case "pause":
      manager.pause()
      result(nil)

    case "stop":
      manager.stop()
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  public func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    eventSink = events
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }
}
