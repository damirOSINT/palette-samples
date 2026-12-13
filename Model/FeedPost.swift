import Foundation

struct FeedPost: Identifiable {
  enum Source: String {
    case video = "dingus21"
    case portrait = "Maskx_Shorts"
  }
  let id: Source
  var liked = false
  var saved = false
  var following = false
  var draft = ""
  var comments: [Comment] = []
  var likeCount: Int { liked ? 498 : 497 }

  struct Comment: Identifiable {
    let id = UUID()
    let text: String
    var liked = false
  }

  var message: String { draft.trimmingCharacters(in: .whitespacesAndNewlines) }

  mutating func like() { liked = true }

  mutating func send() {
    guard !message.isEmpty else { return }
    comments.insert(Comment(text: message), at: 0)
    draft = ""
  }
}

// FeedScroll.transform in MargyT 8eb71f5. Distances are fractions of one page.
struct PageMotion: Equatable {
  var angle = 0.0, scale = 1.0, offset = 0.0, dim = 0.0, pivot = 0.5

  init(position: Double, effect: Int, strength: Int, depth: Bool, reduceMotion: Bool) {
    guard !reduceMotion, abs(position) > 0.03, abs(position) < 1 else { return }
    let distance = (abs(position) - 0.03) / 0.97
    let signed = position < 0 ? -distance : distance
    let k = Double(min(100, max(10, strength))) / 100
    let amount = k * distance
    switch effect {
    case 1:
      pivot = position < 0 ? 1 : 0
      angle = -90 * k * signed
    case 2, 3:
      if position < 0 {
        scale -= (effect == 2 ? 0.25 : 0.08) * amount
        offset = -signed
        dim = (effect == 2 ? 0.6 : 0.3) * amount
      }
    case 4:
      scale -= 0.15 * amount
      dim = 0.3 * amount
    case 5: angle = 30 * k * signed
    case 6: dim = amount
    default: break
    }
    if depth {
      scale *= 1 - 0.12 * distance
      dim = min(1, dim + 0.35 * distance)
    }
  }
}
