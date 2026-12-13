#if os(iOS)
import SwiftUI

struct FeedComments: View {
  @Environment(Demo.self) private var demo
  @Environment(\.dismiss) private var dismiss
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.dynamicTypeSize) private var textSize
  @Binding var post: FeedPost
  @FocusState private var writing: Bool

  private var animate: Bool { !reduceMotion && demo.p.look.animateLists }
  private var rise: CGFloat {
    switch demo.p.look.strength {
    case .soft: 7
    case .normal: 14
    case .strong: 21
    }
  }

  var body: some View {
    NavigationStack {
      Group {
        if post.comments.isEmpty {
          Text("Пока нет комментариев")
            .font(.headline).foregroundStyle(demo.secondaryInk)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
          ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
              ForEach($post.comments) { $comment in
                HStack(alignment: .top, spacing: 12) {
                  VStack(alignment: .leading, spacing: 4) {
                    Text("Вы").font(.subheadline.weight(.semibold)).foregroundStyle(
                      demo.secondaryInk)
                    Text(comment.text).textSelection(.enabled)
                      .font(demo.p.look.font.face(.body)).fixedSize(
                        horizontal: false, vertical: true)
                  }
                  Spacer(minLength: 0)
                  Button {
                    comment.liked.toggle()
                  } label: {
                    Image(resource: comment.liked ? "feed_like_active" : "feed_like")
                      .renderingMode(.template).resizable().scaledToFit()
                      .frame(width: 20, height: 20)
                      .foregroundStyle(comment.liked ? demo.tint : demo.secondaryInk)
                      .frame(width: 44, height: 44).contentShape(Rectangle())
                  }
                  .buttonStyle(FeedPress(look: demo.p.look))
                  .accessibilityLabel(comment.liked ? "Убрать отметку Нравится" : "Нравится")
                  .accessibilityAddTraits(comment.liked ? .isSelected : [])
                }
                .transition(animate ? .offset(y: rise).combined(with: .opacity) : .identity)
              }
            }.padding(.horizontal, 20).padding(.vertical, 12)
          }
          .scrollDismissesKeyboard(.interactively)
        }
      }
      .foregroundStyle(demo.ink)
      .safeAreaInset(edge: .bottom) { composer }
      .background(demo.canvas)
      .navigationTitle("Комментарии")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("Закрыть", systemImage: "xmark") { dismiss() }
            .accessibilityIdentifier("comments.close")
        }
      }
    }
    .environment(\.colorScheme, demo.p.dark ? .dark : .light)
    .presentationDetents(textSize.isAccessibilitySize ? [.large] : [.fraction(0.62), .large])
    .presentationDragIndicator(.visible)
  }

  private var composer: some View {
    HStack(alignment: .bottom, spacing: 8) {
      TextField("Добавить комментарий…", text: $post.draft, axis: .vertical)
        .lineLimit(1...4).focused($writing)
        .font(demo.p.look.font.face(.body))
        .foregroundStyle(demo.ink)
        .padding(.horizontal, 16).padding(.vertical, 10)
        .frame(minHeight: 48)
        .background(demo.ink.opacity(0.08), in: .rect(cornerRadius: 24))
        .accessibilityIdentifier("comments.draft")
      Button {
        withAnimation(animate ? .easeOut(duration: 0.26) : nil) { post.send() }
        writing = false
      } label: {
        Image(systemName: "arrow.up").font(.title3.bold())
          .frame(width: 46, height: 46).foregroundStyle(demo.controlInk)
      }
      .buttonStyle(.plain)
      .glassEffect(.regular.tint(demo.control).interactive(), in: .circle)
      .disabled(post.message.isEmpty)
      .opacity(post.message.isEmpty ? 0.5 : 1)
      .accessibilityLabel("Отправить").accessibilityIdentifier("comments.send")
    }
    .padding(.horizontal, 16).padding(.vertical, 8)
  }
}
#endif
