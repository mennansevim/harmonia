import AVFoundation
import Flutter

/// `vocalart/audio_codec`: shrinks a choir WAV to AAC before it goes to the
/// choir's Drive, and decodes it back to mono PCM16 for the loudness outline.
/// The Dart side keeps the WAV when anything here fails.
enum AudioCodec {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "vocalart/audio_codec", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard let args = call.arguments as? [String: Any],
        let from = args["from"] as? String,
        let to = args["to"] as? String
      else {
        result(FlutterError(code: "bad_args", message: nil, details: nil))
        return
      }
      let work: (URL, URL) throws -> Void
      switch call.method {
      case "compress": work = compress
      case "decode": work = decodeMono16
      default:
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let source = URL(fileURLWithPath: from)
        let target = URL(fileURLWithPath: to)
        do {
          try? FileManager.default.removeItem(at: target)
          try work(source, target)
          DispatchQueue.main.async { result(nil) }
        } catch {
          try? FileManager.default.removeItem(at: target)
          DispatchQueue.main.async {
            result(FlutterError(code: "codec", message: "\(error)", details: nil))
          }
        }
      }
    }
  }

  enum Failure: Error { case buffer, format }

  /// AAC-LC at 96 kbps per channel in an M4A container (the extension picks
  /// the container).
  static func compress(_ from: URL, _ to: URL) throws {
    let input = try AVAudioFile(forReading: from)
    let format = input.processingFormat
    let settings: [String: Any] = [
      AVFormatIDKey: kAudioFormatMPEG4AAC,
      AVSampleRateKey: format.sampleRate,
      AVNumberOfChannelsKey: format.channelCount,
      AVEncoderBitRateKey: 96_000 * Int(format.channelCount),
    ]
    // Scoped so the file is closed (and its header written) before returning.
    do {
      let output = try AVAudioFile(
        forWriting: to, settings: settings, commonFormat: format.commonFormat,
        interleaved: format.isInterleaved)
      guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 8192) else {
        throw Failure.buffer
      }
      while input.framePosition < input.length {
        try input.read(into: buffer)
        if buffer.frameLength == 0 { break }
        try output.write(from: buffer)
      }
    }
  }

  /// Any readable file as mono PCM16 WAV: channels are averaged.
  static func decodeMono16(_ from: URL, _ to: URL) throws {
    let input = try AVAudioFile(forReading: from)
    let format = input.processingFormat
    guard format.commonFormat == .pcmFormatFloat32,
      let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 8192)
    else { throw Failure.format }
    let channels = Int(format.channelCount)
    var pcm = Data()
    pcm.reserveCapacity(Int(input.length) * 2)
    while input.framePosition < input.length {
      try input.read(into: buffer)
      let frames = Int(buffer.frameLength)
      if frames == 0 { break }
      guard let data = buffer.floatChannelData else { throw Failure.buffer }
      for i in 0..<frames {
        var sum: Float = 0
        for c in 0..<channels { sum += data[c][i] }
        let value = max(-1, min(1, sum / Float(channels)))
        pcm.append(le: Int16(value * 32767))
      }
    }
    var out = Data()
    let rate = UInt32(format.sampleRate)
    out.append(contentsOf: Array("RIFF".utf8))
    out.append(le: UInt32(36 + pcm.count))
    out.append(contentsOf: Array("WAVEfmt ".utf8))
    out.append(le: UInt32(16))
    out.append(le: UInt16(1))
    out.append(le: UInt16(1))
    out.append(le: rate)
    out.append(le: rate * 2)
    out.append(le: UInt16(2))
    out.append(le: UInt16(16))
    out.append(contentsOf: Array("data".utf8))
    out.append(le: UInt32(pcm.count))
    out.append(pcm)
    try out.write(to: to)
  }
}

extension Data {
  fileprivate mutating func append<T: FixedWidthInteger>(le value: T) {
    var little = value.littleEndian
    Swift.withUnsafeBytes(of: &little) { append(contentsOf: $0) }
  }
}
