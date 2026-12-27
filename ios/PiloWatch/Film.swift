import ImageIO
import SwiftUI

final class Reel {
  private static var shelf: [String: Reel] = [:]

  let frames: [CGImage]
  let step: Double

  static func named(_ name: String) -> Reel? {
    if let reel = shelf[name] { return reel }
    guard
      let url = Bundle.main.url(forResource: name, withExtension: "heics", subdirectory: "Films"),
      let source = CGImageSourceCreateWithURL(url as CFURL, nil)
    else { return nil }
    let reel = Reel(source)
    shelf = [name: reel]
    return reel
  }

  private init(_ source: CGImageSource) {
    let whole = [kCGImageSourceShouldCacheImmediately: true] as CFDictionary
    frames = (0..<CGImageSourceGetCount(source)).compactMap {
      CGImageSourceCreateImageAtIndex(source, $0, whole)
    }
    let told = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
    let film = told?[kCGImagePropertyHEICSDictionary] as? [CFString: Any]
    step = film?[kCGImagePropertyHEICSUnclampedDelayTime] as? Double ?? 0.05
  }
}

struct Film: View {
  @Environment(\.accessibilityReduceMotion) private var isStill
  @Environment(\.isLuminanceReduced) private var isDim
  let name: String
  @State private var reel: Reel?

  var body: some View {
    TimelineView(.animation(minimumInterval: reel?.step ?? 1, paused: isStill || isDim)) { time in
      if let reel, !reel.frames.isEmpty {
        let turn = isStill ? 0 : Int(time.date.timeIntervalSinceReferenceDate / reel.step)
        Image(decorative: reel.frames[turn % reel.frames.count], scale: 1).resizable().scaledToFit()
      } else {
        Color.clear.aspectRatio(1, contentMode: .fit)
      }
    }
    .task(id: name) { reel = Reel.named(name) }
    .accessibilityHidden(true)
  }
}
