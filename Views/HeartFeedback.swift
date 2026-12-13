#if os(iOS)
import SwiftUI

struct TapHeart: Identifiable {
  let id = UUID()
  let point: CGPoint
}

struct HeartFeedback: View {
  let reduced: Bool
  @State private var expanded = false
  @State private var finished = false

  var body: some View {
    ZStack {
      if !reduced {
        ForEach(0..<8, id: \.self) { i in
          Circle().fill(.white).frame(width: 6, height: 6)
            .offset(y: expanded ? -70 : -24)
            .rotationEffect(.degrees(Double(i) * 45))
            .opacity(expanded ? 0 : 1)
        }
      }
      Image(resource: "feed_like_active").resizable().scaledToFit()
        .frame(width: 96, height: 96)
        .rotationEffect(.degrees(reduced ? 0 : -12))
        .scaleEffect(reduced || expanded ? 1 : 0.25)
    }
    .opacity(finished ? 0 : 1)
    .offset(y: finished && !reduced ? -46 : 0)
    .task {
      if !reduced { withAnimation(.spring(duration: 0.32, bounce: 0.32)) { expanded = true } }
      do { try await Task.sleep(for: .milliseconds(350)) } catch { return }
      withAnimation(.easeOut(duration: 0.24)) { finished = true }
    }
  }
}
#endif
