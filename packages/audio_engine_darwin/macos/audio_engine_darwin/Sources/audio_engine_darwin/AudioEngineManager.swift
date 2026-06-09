import AVFoundation
import Foundation

final class AudioEngineManager {
  static let shared = AudioEngineManager()

  private let engine = AVAudioEngine()
  private let playerA = AVAudioPlayerNode()
  private let playerB = AVAudioPlayerNode()
  private let mixerA = AVAudioMixerNode()
  private let mixerB = AVAudioMixerNode()

  private var activePlayer: AVAudioPlayerNode?
  private var inactivePlayer: AVAudioPlayerNode?
  private var activeMixer: AVAudioMixerNode?
  private var inactiveMixer: AVAudioMixerNode?
  private var useA = true

  private var currentFile: AVAudioFile?
  private var nextFile: AVAudioFile?
  private var nextConfig: PlaybackConfig?

  private var cueIn: TimeInterval = 0
  private var cueOut: TimeInterval = 0
  private var fadeIn: TimeInterval = 0
  private var fadeOut: TimeInterval = 0
  private var volume: Float = 1.0
  private var loopCueRegion = false
  private var crossfadeDuration: TimeInterval = 0
  private var gapDuration: TimeInterval = 0

  private var positionTimer: Timer?
  private var fadeTimer: Timer?
  private var playbackStartTime: Date?
  private var playbackStartOffset: TimeInterval = 0
  private var isPaused = false
  private var isPlaying = false
  private var crossfadeStarted = false

  var onEvent: (([String: Any]) -> Void)?

  struct PlaybackConfig {
    var uri: String
    var bookmark: String?
    var cueInMs: Double
    var cueOutMs: Double
    var fadeInMs: Double
    var fadeOutMs: Double
    var volume: Double
    var loopCueRegion: Bool
    var crossfadeMs: Double
    var gapMs: Double
  }

  private init() {
    engine.attach(playerA)
    engine.attach(playerB)
    engine.attach(mixerA)
    engine.attach(mixerB)
    engine.connect(playerA, to: mixerA, format: nil)
    engine.connect(playerB, to: mixerB, format: nil)
    engine.connect(mixerA, to: engine.mainMixerNode, format: nil)
    engine.connect(mixerB, to: engine.mainMixerNode, format: nil)
    mixerA.outputVolume = 0
    mixerB.outputVolume = 0
    activePlayer = playerA
    inactivePlayer = playerB
    activeMixer = mixerA
    inactiveMixer = mixerB
  }

  func resolveURL(uri: String, bookmark: String?) -> URL? {
    if let bookmark = bookmark, let data = Data(base64Encoded: bookmark) {
      var isStale = false
      #if os(macOS)
      if let url = try? URL(
        resolvingBookmarkData: data,
        options: .withSecurityScope,
        relativeTo: nil,
        bookmarkDataIsStale: &isStale
      ) {
        _ = url.startAccessingSecurityScopedResource()
        return url
      }
      #else
      if let url = try? URL(
        resolvingBookmarkData: data,
        options: [],
        relativeTo: nil,
        bookmarkDataIsStale: &isStale
      ) {
        _ = url.startAccessingSecurityScopedResource()
        return url
      }
      #endif
    }
    let url = URL(fileURLWithPath: uri)
    if FileManager.default.fileExists(atPath: url.path) {
      return url
    }
    return URL(string: uri)
  }

  func createBookmark(uri: String) -> String? {
    let url = URL(fileURLWithPath: uri)
    #if os(macOS)
    guard let data = try? url.bookmarkData(
      options: .withSecurityScope,
      includingResourceValuesForKeys: nil,
      relativeTo: nil
    ) else { return nil }
    #else
    guard let data = try? url.bookmarkData(
      options: [],
      includingResourceValuesForKeys: nil,
      relativeTo: nil
    ) else { return nil }
    #endif
    return data.base64EncodedString()
  }

  func getDurationMs(uri: String, bookmark: String?) -> Double {
    guard let url = resolveURL(uri: uri, bookmark: bookmark),
          let file = try? AVAudioFile(forReading: url) else { return 0 }
    let rate = file.fileFormat.sampleRate
    return Double(file.length) / rate * 1000
  }

  func generateWaveformPeaks(uri: String, bookmark: String?, pointCount: Int) -> [Double] {
    guard let url = resolveURL(uri: uri, bookmark: bookmark),
          let file = try? AVAudioFile(forReading: url) else {
      return Array(repeating: 0, count: pointCount)
    }

    let totalFrames = Int(file.length)
    guard totalFrames > 0 else { return Array(repeating: 0, count: pointCount) }

    let framesPerPoint = max(1, totalFrames / pointCount)
    var peaks = [Double]()
    peaks.reserveCapacity(pointCount)

    guard let buffer = AVAudioPCMBuffer(
      pcmFormat: file.processingFormat,
      frameCapacity: AVAudioFrameCount(framesPerPoint)
    ) else { return Array(repeating: 0, count: pointCount) }

    for i in 0..<pointCount {
      let startFrame = AVAudioFramePosition(i * framesPerPoint)
      if startFrame >= file.length { break }
      file.framePosition = startFrame
      let readCount = min(framesPerPoint, Int(file.length - startFrame))
      buffer.frameLength = 0
      try? file.read(into: buffer, frameCount: AVAudioFrameCount(readCount))
      let peak = bufferPeak(buffer)
      peaks.append(peak)
    }

    while peaks.count < pointCount {
      peaks.append(0)
    }
    return peaks
  }

  private func bufferPeak(_ buffer: AVAudioPCMBuffer) -> Double {
    guard let channelData = buffer.floatChannelData else { return 0 }
    let frameLength = Int(buffer.frameLength)
    guard frameLength > 0 else { return 0 }
    var maxVal: Float = 0
    let channels = Int(buffer.format.channelCount)
    for ch in 0..<channels {
      let data = channelData[ch]
      for i in 0..<frameLength {
        maxVal = max(maxVal, abs(data[i]))
      }
    }
    return Double(maxVal)
  }

  func armNext(config: PlaybackConfig) {
    nextConfig = config
    if let url = resolveURL(uri: config.uri, bookmark: config.bookmark) {
      nextFile = try? AVAudioFile(forReading: url)
    }
  }

  func play(config: PlaybackConfig) {
    stopInternal(emitEvent: false)
    crossfadeDuration = config.crossfadeMs / 1000
    gapDuration = config.gapMs / 1000
    nextConfig = nil
    nextFile = nil
    crossfadeStarted = false
  useA = true
    activePlayer = playerA
    inactivePlayer = playerB
    activeMixer = mixerA
    inactiveMixer = mixerB
    startPlayback(config: config, on: activePlayer!, mixer: activeMixer!)
  }

  func pause() {
    guard isPlaying, !isPaused else { return }
    isPaused = true
    activePlayer?.pause()
    inactivePlayer?.pause()
    stopTimers()
    emitEvent(state: "paused")
  }

  func resume() {
    guard isPaused else { return }
    isPaused = false
    activePlayer?.play()
    startPositionTimer()
    emitEvent(state: "playing")
  }

  func stop() {
    stopInternal(emitEvent: true)
  }

  private func stopInternal(emitEvent: Bool) {
    stopTimers()
    playerA.stop()
    playerB.stop()
    mixerA.outputVolume = 0
    mixerB.outputVolume = 0
    isPlaying = false
    isPaused = false
    crossfadeStarted = false
    currentFile = nil
    if emitEvent {
      emitEvent(state: "stopped")
    }
  }

  private func startPlayback(
    config: PlaybackConfig,
    on player: AVAudioPlayerNode,
    mixer: AVAudioMixerNode
  ) {
    guard let url = resolveURL(uri: config.uri, bookmark: config.bookmark),
          let file = try? AVAudioFile(forReading: url) else {
      emitEvent(state: "stopped", error: "Cannot open audio file")
      return
    }

    cueIn = config.cueInMs / 1000
    fadeIn = config.fadeInMs / 1000
    fadeOut = config.fadeOutMs / 1000
    volume = Float(config.volume)
    loopCueRegion = config.loopCueRegion

    let sampleRate = file.fileFormat.sampleRate
    let totalDuration = Double(file.length) / sampleRate
    let effectiveCueOut = config.cueOutMs > 0 ? config.cueOutMs / 1000 : totalDuration
    cueOut = min(effectiveCueOut, totalDuration)

    currentFile = file
    if !engine.isRunning {
      try? engine.start()
    }

    scheduleSegment(file: file, player: player, mixer: mixer)
    isPlaying = true
    isPaused = false
    playbackStartOffset = cueIn
    playbackStartTime = Date()
    startPositionTimer()
    emitEvent(state: "playing", durationMs: (cueOut - cueIn) * 1000)
  }

  private func scheduleSegment(
    file: AVAudioFile,
    player: AVAudioPlayerNode,
    mixer: AVAudioMixerNode
  ) {
    let sampleRate = file.fileFormat.sampleRate
    let startFrame = AVAudioFramePosition(cueIn * sampleRate)
    let endFrame = AVAudioFramePosition(cueOut * sampleRate)
    let frameCount = AVAudioFrameCount(max(0, endFrame - startFrame))

    player.stop()
    mixer.outputVolume = fadeIn > 0 ? 0 : volume

    player.scheduleSegment(
      file,
      startingFrame: startFrame,
      frameCount: frameCount,
      at: nil
    ) { [weak self] in
      DispatchQueue.main.async {
        self?.handleSegmentComplete()
      }
    }

    player.play()
    if fadeIn > 0 {
      animateVolume(mixer: mixer, from: 0, to: volume, duration: fadeIn)
    }
    scheduleFadeOut(mixer: mixer)
  }

  private func scheduleFadeOut(mixer: AVAudioMixerNode) {
    fadeTimer?.invalidate()
    let segmentDuration = cueOut - cueIn
    let fadeOutStart = segmentDuration - fadeOut - crossfadeDuration
    guard fadeOutStart > 0, fadeOut > 0 || crossfadeDuration > 0 else { return }

    fadeTimer = Timer.scheduledTimer(withTimeInterval: fadeOutStart, repeats: false) { [weak self] _ in
      guard let self = self else { return }
      if self.crossfadeDuration > 0, let next = self.nextConfig {
        self.startCrossfade(to: next)
      } else if self.fadeOut > 0 {
        self.animateVolume(mixer: mixer, from: self.volume, to: 0, duration: self.fadeOut)
      }
    }
  }

  private func startCrossfade(to config: PlaybackConfig) {
    guard !crossfadeStarted else { return }
    crossfadeStarted = true
    guard let inactive = inactivePlayer, let inactiveMix = inactiveMixer,
          let activeMix = activeMixer else { return }

    startPlayback(config: config, on: inactive, mixer: inactiveMix)

    let duration = crossfadeDuration
    animateVolume(mixer: activeMix, from: volume, to: 0, duration: duration)
    animateVolume(mixer: inactiveMix, from: 0, to: Float(config.volume), duration: duration)

    let oldActive = activePlayer
    activePlayer = inactive
    inactivePlayer = oldActive
    let oldActiveMixer = activeMixer
    activeMixer = inactiveMix
    inactiveMixer = oldActiveMixer
    useA.toggle()
    crossfadeStarted = false
    nextConfig = nil
  }

  private func animateVolume(
    mixer: AVAudioMixerNode,
    from: Float,
    to: Float,
    duration: TimeInterval
  ) {
    let steps = max(1, Int(duration / 0.02))
    let stepDuration = duration / Double(steps)
    var step = 0
    Timer.scheduledTimer(withTimeInterval: stepDuration, repeats: true) { timer in
      step += 1
      let progress = Float(step) / Float(steps)
      mixer.outputVolume = from + (to - from) * progress
      if step >= steps {
        timer.invalidate()
        mixer.outputVolume = to
      }
    }
  }

  private func handleSegmentComplete() {
    if loopCueRegion, let file = currentFile, let player = activePlayer, let mixer = activeMixer {
      scheduleSegment(file: file, player: player, mixer: mixer)
      return
    }

    isPlaying = false
    stopTimers()
    emitEvent(state: "stopped", trackEnded: true)
  }

  private func startPositionTimer() {
    positionTimer?.invalidate()
    positionTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
      self?.emitPosition()
    }
  }

  private func stopTimers() {
    positionTimer?.invalidate()
    positionTimer = nil
    fadeTimer?.invalidate()
    fadeTimer = nil
  }

  private func emitPosition() {
    guard isPlaying, !isPaused, let start = playbackStartTime else { return }
    let elapsed = Date().timeIntervalSince(start)
    let position = playbackStartOffset + elapsed
    let durationMs = (cueOut - cueIn) * 1000
  let positionMs = min(position * 1000, durationMs)
    emitEvent(state: "playing", positionMs: positionMs, durationMs: durationMs)
  }

  private func emitEvent(
    state: String,
    positionMs: Double = 0,
    durationMs: Double = 0,
    trackEnded: Bool = false,
    error: String? = nil
  ) {
    var event: [String: Any] = [
      "state": state,
      "positionMs": positionMs,
      "durationMs": durationMs,
      "trackEnded": trackEnded,
    ]
    if let error = error {
      event["error"] = error
    }
    onEvent?(event)
  }
}
