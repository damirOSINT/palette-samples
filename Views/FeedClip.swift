#if os(iOS)
import AVFoundation
import SwiftUI
import UIKit

// The entire source frame stays visible, including on tall phones.
struct FeedClip: UIViewRepresentable {
  @Environment(\.scenePhase) private var phase
  let paused: Bool

  final class Surface: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    let queue = AVQueuePlayer()
    private var loop: AVPlayerLooper?

    override init(frame: CGRect) {
      super.init(frame: frame)
      backgroundColor = .black
      guard let url = Bundle.module.url(forResource: "Gubby", withExtension: "mp4"),
        let screen = layer as? AVPlayerLayer
      else {
        assertionFailure("Missing feed video or player layer")
        return
      }
      queue.isMuted = true
      loop = AVPlayerLooper(player: queue, templateItem: AVPlayerItem(url: url))
      screen.videoGravity = .resizeAspect
      screen.player = queue
    }
    required init?(coder: NSCoder) { fatalError("No storyboard") }
  }

  func makeUIView(context: Context) -> Surface { Surface(frame: .zero) }
  func updateUIView(_ surface: Surface, context: Context) {
    if paused || phase != .active { surface.queue.pause() } else { surface.queue.play() }
  }
  static func dismantleUIView(_ surface: Surface, coordinator: ()) {
    surface.queue.pause()
  }
}
#endif
