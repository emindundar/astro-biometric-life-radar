import Foundation
import ImageIO

let (from, to) = (
  URL(fileURLWithPath: CommandLine.arguments[1]), URL(fileURLWithPath: CommandLine.arguments[2])
)
let film = CGImageSourceCreateWithURL(from as CFURL, nil)!
let count = CGImageSourceGetCount(film)
let told = CGImageSourceCopyPropertiesAtIndex(film, 0, nil) as! [CFString: Any]
let step = (told[kCGImagePropertyWebPDictionary] as! [CFString: Any])[
  kCGImagePropertyWebPDelayTime]!
let out = CGImageDestinationCreateWithURL(to as CFURL, "public.heics" as CFString, count, nil)!
CGImageDestinationSetProperties(
  out, [kCGImagePropertyHEICSDictionary: [kCGImagePropertyHEICSLoopCount: 0]] as CFDictionary)
for index in 0..<count {
  CGImageDestinationAddImage(
    out, CGImageSourceCreateImageAtIndex(film, index, nil)!,
    [
      kCGImageDestinationLossyCompressionQuality: 0.8,
      kCGImagePropertyHEICSDictionary: [kCGImagePropertyHEICSDelayTime: step],
    ] as CFDictionary)
}
guard CGImageDestinationFinalize(out) else { fatalError("\(to.path)") }
