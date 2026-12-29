// swift encode.swift FOLDER_OF_JPGS OUT.mp4 FPS: joins numbered pictures into a silent H.264 film.
import AVFoundation
import ImageIO

let arguments = CommandLine.arguments
let folder = URL(fileURLWithPath: arguments[1])
let out = URL(fileURLWithPath: arguments[2])
let fps = Int32(arguments[3])!
let names = try FileManager.default.contentsOfDirectory(atPath: folder.path)
  .filter { $0.hasSuffix(".jpg") }.sorted()

func picture(_ name: String) -> CGImage {
  let source = CGImageSourceCreateWithURL(folder.appendingPathComponent(name) as CFURL, nil)!
  return CGImageSourceCreateImageAtIndex(source, 0, nil)!
}

let first = picture(names[0])
try? FileManager.default.removeItem(at: out)
let writer = try AVAssetWriter(outputURL: out, fileType: .mp4)
writer.shouldOptimizeForNetworkUse = true
let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
  AVVideoCodecKey: AVVideoCodecType.h264,
  AVVideoWidthKey: first.width,
  AVVideoHeightKey: first.height,
  AVVideoCompressionPropertiesKey: [
    AVVideoAverageBitRateKey: 1_400_000,
    AVVideoMaxKeyFrameIntervalKey: fps,  // jumps to a scene land exactly
    AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
  ],
])
let adaptor = AVAssetWriterInputPixelBufferAdaptor(
  assetWriterInput: input,
  sourcePixelBufferAttributes: [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
    kCVPixelBufferWidthKey as String: first.width,
    kCVPixelBufferHeightKey as String: first.height,
  ])
writer.add(input)
writer.startWriting()
writer.startSession(atSourceTime: .zero)
for (index, name) in names.enumerated() {
  autoreleasepool {
    while !input.isReadyForMoreMediaData { usleep(2000) }
    var buffer: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &buffer)
    CVPixelBufferLockBaseAddress(buffer!, [])
    let context = CGContext(
      data: CVPixelBufferGetBaseAddress(buffer!), width: first.width, height: first.height,
      bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer!),
      space: CGColorSpace(name: CGColorSpace.sRGB)!,
      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
        | CGBitmapInfo.byteOrder32Little.rawValue)!
    context.draw(picture(name), in: CGRect(x: 0, y: 0, width: first.width, height: first.height))
    CVPixelBufferUnlockBaseAddress(buffer!, [])
    adaptor.append(buffer!, withPresentationTime: CMTime(value: Int64(index), timescale: fps))
  }
}
input.markAsFinished()
let done = DispatchSemaphore(value: 0)
writer.finishWriting { done.signal() }
done.wait()
print(writer.status == .completed ? "\(names.count) frames" : "failed: \(String(describing: writer.error))")
