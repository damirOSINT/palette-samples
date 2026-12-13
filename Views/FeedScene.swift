#if os(iOS)
import SwiftUI
import UIKit

struct FeedPage: View {
  @Environment(Demo.self) private var demo
  @Environment(\.dismiss) private var dismiss
  @State private var fullscreen = false

  var body: some View {
    @Bindable var model = demo
    NavigationStack {
      GeometryReader { geo in
        HStack(spacing: 0) {
          if geo.size.width >= 730 && geo.size.height >= 540 {
            FeedScene(embedded: true)
              .frame(width: min(410, geo.size.width * 0.45, geo.size.height * 0.53))
              .clipShape(.rect(cornerRadius: 32))
              .padding([.vertical, .leading], 16)
          }
          Form { FeedSettings(settings: $model.p.currentFeed) }.scrollContentBackground(.hidden)
        }.background(demo.canvas)
      }
      .navigationTitle("Лента")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Готово") { dismiss() }
        }
        ToolbarItem(placement: .primaryAction) {
          Button("Открыть ленту", systemImage: "play.rectangle") { fullscreen = true }
        }
      }
      .fullScreenCover(isPresented: $fullscreen) { FeedScene() }
    }
  }
}

struct FeedScene: View {
  @Environment(Demo.self) private var demo
  @Environment(\.dismiss) private var dismiss
  @Environment(\.dynamicTypeSize) private var textSize
  @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var activeTab: FeedNavigation.Tab = .forYou
  @State private var posts: [FeedPost]
  @State private var position: FeedPost.Source?
  @State private var paused = false
  @State private var showControls = false
  private let embedded: Bool
  private var options: FeedOptions { demo.p.currentFeed }
  private var largeText: Bool { textSize.isAccessibilitySize }

  init(embedded: Bool = false, portraitStill: Bool = false) {
    self.embedded = embedded
    let video = FeedPost(id: .video)
    let still = FeedPost(id: .portrait)
    _posts = State(initialValue: portraitStill ? [still, video] : [video, still])
  }

  var body: some View {
    GeometryReader { geo in
      let wide = !embedded && geo.size.width >= 680
      let bottom = embedded ? 16.0 : (wide ? 8.0 : -3.0)
      let inset = (embedded ? 0 : geo.safeAreaInsets.bottom) + bottom + (wide ? 64 : 56)
      let effect = options.effect
      let depth = options.depth
      let strength = options.strength
      let reduced = reduceMotion
      ZStack {
        ScrollView(.vertical) {
          LazyVStack(spacing: 0) {
            ForEach($posts) { $post in
              FeedCard(
                post: $post, paused: $paused, showControls: $showControls,
                active: post.id == (position ?? posts.first?.id), wide: wide, bottomInset: inset
              )
              .containerRelativeFrame([.horizontal, .vertical])
              .clipped()
              .visualEffect { view, proxy in
                let h = max(1, proxy.size.height)
                let y = proxy.frame(in: .scrollView(axis: .vertical)).minY
                let motion = PageMotion(
                  position: y / h, effect: effect, strength: strength,
                  depth: depth, reduceMotion: reduced)
                return
                  view
                  .scaleEffect(motion.scale)
                  .rotation3DEffect(
                    .degrees(motion.angle), axis: (x: 1, y: 0, z: 0),
                    anchor: UnitPoint(x: 0.5, y: motion.pivot), perspective: 1 / 3.5
                  )
                  .offset(y: motion.offset * h)
                  .opacity(1 - motion.dim)
              }
            }
          }.scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $position, anchor: .center)
        .scrollIndicators(.hidden)
        .background(.black)
        .ignoresSafeArea(.container, edges: embedded ? [] : .all)
        .onChange(of: position) {
          paused = false
          showControls = false
        }
        VStack(spacing: 0) {
          header(wide: wide).shadow(color: .black.opacity(0.42), radius: 2, y: 1)
            .padding(.horizontal, wide ? 22 : 6)
          Spacer(minLength: 0)
          FeedBar(music: options.music, wide: wide)
            .frame(maxWidth: wide ? min(720, geo.size.width * 0.80) : .infinity)
            .padding(.horizontal, 7).padding(.bottom, bottom)
        }
      }
    }
    .foregroundStyle(.white).environment(\.colorScheme, .dark)
    .statusBarHidden(options.fullscreen && !embedded)
    .accessibilityAction(.escape) { if !embedded { dismiss() } }
  }

  private func header(wide: Bool) -> some View {
    HStack(spacing: 0) {
      LiveMark().opacity(options.hideLive ? 0 : 1)
        .accessibilityHidden(options.hideLive)
        .frame(width: 44, height: 44)
      Spacer(minLength: 4)
      if !options.simple && largeText {
        SwiftUI.Menu {
          ForEach(demo.navigation.tabs, id: \.self) { tab in
            Button(tab.rawValue) { activeTab = tab }
          }
        } label: {
          HStack(spacing: 5) {
            Text(demo.navigation.active(activeTab)?.rawValue ?? "Лента").font(.caption.bold())
              .lineLimit(2).minimumScaleFactor(0.75)
            Image(systemName: "chevron.down").font(.body)
          }.frame(minHeight: 44).contentShape(Rectangle())
        }.tint(.white)
      } else if !options.simple {
        HStack(spacing: wide ? 28 : 15) {
          ForEach(demo.navigation.tabs, id: \.self) { tab in
            let active = demo.navigation.active(activeTab) == tab
            Button {
              activeTab = tab
            } label: {
              Text(tab.rawValue).fontWeight(active ? .bold : .semibold)
                .opacity(active ? 1 : 0.72)
                .overlay(alignment: .bottom) {
                  if active { Capsule().frame(width: 24, height: 2).offset(y: 10) }
                }.frame(minHeight: 44).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityAddTraits(active ? .isSelected : [])
          }
        }.font(wide ? .title3 : .callout).lineLimit(1).minimumScaleFactor(0.78)
      }
      Spacer(minLength: 4)
      if !embedded && (paused || showControls || largeText || voiceOver) {
        Button {
          dismiss()
        } label: {
          Image(systemName: "chevron.down").font(.system(size: 17, weight: .semibold))
            .frame(width: 44, height: 44).contentShape(Circle())
        }
        .buttonStyle(.plain).glassEffect(.regular.interactive(), in: .circle)
        .accessibilityLabel("Закрыть ленту").keyboardShortcut(.cancelAction)
      } else {
        Image(systemName: "magnifyingglass").font(.system(size: 21, weight: .medium))
          .frame(width: 44, height: 44).accessibilityLabel("Поиск")
      }
    }.padding(.top, embedded ? 12 : (wide ? 10 : 0))
  }

}

private struct FeedCard: View {
  @Environment(Demo.self) private var demo
  @Environment(\.dynamicTypeSize) private var textSize
  @Environment(\.accessibilityReduceTransparency) private var solidBackgrounds
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.locale) private var locale
  @Binding var post: FeedPost
  @Binding var paused: Bool
  @Binding var showControls: Bool
  let active: Bool
  let wide: Bool
  let bottomInset: CGFloat
  @State private var commentsOpen = false
  @State private var heart: TapHeart?
  private var largeText: Bool { textSize.isAccessibilitySize }
  private var portraitStill: Bool { post.id == .portrait }
  private var options: FeedOptions { demo.p.currentFeed }
  private var creator: Image {
    portraitStill ? Image(resource: "Maskx", type: "jpg") : Image(resource: "dingus21")
  }

  var body: some View {
    GeometryReader { geo in
      let margin: CGFloat = wide ? 28 : 12
      let compact = geo.size.height - bottomInset < 560
      ZStack(alignment: .bottom) {
        media
          .frame(width: geo.size.width, height: geo.size.height)
          .clipped()
          .contentShape(Rectangle())
          .gesture(
            SpatialTapGesture(count: 2).exclusively(before: SpatialTapGesture())
              .onEnded { tap in
                switch tap {
                case .first(let event):
                  post.like()
                  heart = TapHeart(point: event.location)
                case .second: singleTap()
                }
              }
          )
          .accessibilityElement(children: .ignore)
          .accessibilityAddTraits(.isButton)
          .accessibilityLabel(
            portraitStill
              ? "Показать или скрыть управление"
              : (paused ? "Воспроизвести видео" : "Приостановить видео")
          )
          .accessibilityAction { singleTap() }
          .accessibilityIdentifier("media.\(post.id.rawValue)")
          .overlay(alignment: .topLeading) {
            if let heart {
              HeartFeedback(reduced: reduceMotion)
                .position(heart.point)
                .id(heart.id)
                .allowsHitTesting(false).accessibilityHidden(true)
            }
          }
        HStack(alignment: .bottom) {
          if largeText {
            ScrollView {
              caption.frame(maxWidth: .infinity, alignment: .leading).padding(10)
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxHeight: geo.size.height * 0.53)
            .background(
              .black.opacity(solidBackgrounds ? 1 : 0.76), in: RoundedRectangle(cornerRadius: 16))
          } else {
            caption
          }
          Spacer(minLength: 0)
          rail(compact: compact || largeText)
        }.padding(.leading, margin).padding(.trailing, margin - 6).padding(
          .bottom, compact ? 8 : 18
        )
        .padding(.bottom, bottomInset)
      }
    }
    #if DEBUG && targetEnvironment(simulator)
    .onAppear {
      if active && ProcessInfo.processInfo.arguments.contains("--comments") { commentsOpen = true }
    }
    #endif
    .sheet(isPresented: $commentsOpen) {
      FeedComments(post: $post)
        .dynamicTypeSize(textSize)
        .presentationDetents(largeText ? [.large] : [.fraction(0.62), .large])
        .presentationDragIndicator(largeText ? .hidden : .visible)
    }
    .onChange(of: active) { if !active { heart = nil } }
  }

  private func singleTap() {
    if portraitStill { showControls.toggle() } else { paused.toggle() }
  }

  @ViewBuilder private var media: some View {
    if portraitStill {
      Image(resource: "GubbyPortrait", type: "jpg").resizable().scaledToFill()
        .overlay {
          LinearGradient(
            stops: [
              .init(color: .black.opacity(0.48), location: 0),
              .init(color: .clear, location: 0.18),
              .init(color: .clear, location: 0.64),
              .init(color: .black.opacity(0.55), location: 1),
            ], startPoint: .top, endPoint: .bottom)
        }
    } else {
      FeedClip(paused: !active || paused || commentsOpen)
        .overlay(alignment: .trailing) {
          LinearGradient(
            stops: [
              .init(color: .clear, location: 0),
              .init(color: .black.opacity(0.52), location: 0.72),
              .init(color: .black.opacity(0.52), location: 1),
            ], startPoint: .leading, endPoint: .trailing)
            .frame(width: largeText ? 165 : 128)
            .allowsHitTesting(false)
        }
        .overlay {
          if paused && active {
            Image(systemName: "play.fill").font(.largeTitle).opacity(0.8)
              .shadow(radius: 3).allowsHitTesting(false)
          }
        }
    }
  }

  private var caption: some View {
    VStack(alignment: .leading, spacing: 7) {
      if !options.simple {
        Repost(author: .narezany)
      }
      Text(post.id.rawValue).font(demo.p.look.font.face(.headline))
        .foregroundStyle(demo.colour(.nickname, .white))
      Text("Gubby в Forsaken 🐰").font(demo.p.look.font.face(.subheadline))
      if !options.simple {
        Text("#gubby  #forsaken  #roblox").font(
          demo.p.look.font.face(.subheadline).weight(.semibold))
      }
    }.frame(maxWidth: 390, alignment: .leading)
      .shadow(color: .black.opacity(0.35), radius: 3, y: 1)
  }

  private func rail(compact: Bool) -> some View {
    VStack(spacing: compact ? 4 : 12) {
      if !options.simple {
        Button {
          post.following.toggle()
        } label: {
          ProfilePicture(image: creator, side: 42, border: true)
            .overlay(alignment: .bottom) {
              Image(systemName: post.following ? "checkmark" : "plus").font(
                .system(size: 13, weight: .bold)
              )
              .foregroundStyle(demo.controlInk)
              .frame(width: 22, height: 22).background(demo.control, in: Circle())
              .symbolEffect(
                .bounce, options: .nonRepeating,
                value: demo.p.look.bounce && !reduceMotion && post.following
              )
              .offset(y: 10)
            }.padding(.bottom, 10).frame(width: 44).contentShape(Rectangle())
        }.accessibilityLabel(post.following ? "Отписаться" : "Подписаться")
      }
      Button {
        post.liked.toggle()
      } label: {
        action("feed_like", post.likeCount, active: post.liked)
      }.accessibilityLabel(post.liked ? "Убрать отметку Нравится" : "Нравится")
        .accessibilityValue(String(post.likeCount))
        .accessibilityIdentifier("like.\(post.id.rawValue)")
        .sensoryFeedback(.impact(weight: .light), trigger: post.liked) { _, liked in liked }
      Button {
        commentsOpen = true
      } label: {
        action("comments", post.comments.count)
      }
      .accessibilityLabel("Комментарии").accessibilityValue(String(post.comments.count))
      .accessibilityIdentifier("comments.\(post.id.rawValue)")
      Button {
        post.saved.toggle()
      } label: {
        action("feed_save", post.saved ? 93 : 92, active: post.saved)
      }.accessibilityLabel(post.saved ? "Убрать из избранного" : "В избранное")
        .accessibilityValue(post.saved ? "93" : "92")
      action("feed_share", 69).accessibilityElement(children: .ignore).accessibilityLabel(
        "Поделились"
      ).accessibilityValue("69")
      if options.dislike { Image(systemName: "hand.thumbsdown.fill").font(.title2) }
      if !options.simple {
        creator.resizable().scaledToFill().frame(width: 38, height: 38)
          .clipShape(Circle()).overlay(Circle().stroke(.black.opacity(0.55), lineWidth: 3))
      }
    }.buttonStyle(FeedPress(look: demo.p.look)).frame(width: largeText ? 78 : 48)
  }

  private func action(_ symbol: String, _ count: Int, active: Bool = false) -> some View {
    let size: CGFloat = options.simple ? 27 : 36
    return VStack(spacing: 0) {
      if symbol == "comments" {
        FeedBubble().frame(width: size, height: size).accessibilityLabel("Комментарии")
      } else {
        Image(resource: active ? symbol + "_active" : symbol).resizable().scaledToFit()
          .frame(width: size, height: size)
      }
      Text(options.formatCount(count, locale: locale)).contentTransition(.numericText())
        .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: count)
        .font(.caption.weight(.medium)).lineLimit(1).minimumScaleFactor(0.75)
    }.frame(minWidth: 44, minHeight: 44)
  }
}

// Rounded speech bubble with three holes, matching the Android reference.
private struct FeedBubble: View {
  var body: some View {
    Canvas { context, size in
      let r = size.width / 36
      context.scaleBy(x: r, y: r)
      context.fill(
        Path(ellipseIn: CGRect(x: 3, y: 4, width: 30, height: 26)), with: .color(.white))
      var bubble = Path()
      bubble.move(to: CGPoint(x: 18, y: 18))
      bubble.addLine(to: CGPoint(x: 18, y: 34))
      bubble.addQuadCurve(to: CGPoint(x: 32, y: 21), control: CGPoint(x: 29, y: 28))
      bubble.closeSubpath()
      context.fill(bubble, with: .color(.white))
      context.blendMode = .destinationOut
      for x: CGFloat in [11, 18, 25] {
        context.fill(
          Path(ellipseIn: CGRect(x: x - 2, y: 15, width: 4, height: 4)), with: .color(.black))
      }
    }
  }
}

// Vector transcription of the TV mark in the supplied iPhone reference.
private struct LiveMark: View {
  var body: some View {
    ZStack {
      Path { path in
        path.move(to: CGPoint(x: 8, y: 1.5))
        path.addLine(to: CGPoint(x: 12, y: 5.5))
        path.addLine(to: CGPoint(x: 16, y: 1.5))
        path.move(to: CGPoint(x: 1.5, y: 8))
        path.addQuadCurve(to: CGPoint(x: 4, y: 5.5), control: CGPoint(x: 1.5, y: 5.5))
        path.addLine(to: CGPoint(x: 20, y: 5.5))
        path.addQuadCurve(to: CGPoint(x: 22.5, y: 8), control: CGPoint(x: 22.5, y: 5.5))
        path.move(to: CGPoint(x: 1.5, y: 20))
        path.addQuadCurve(to: CGPoint(x: 4, y: 22.5), control: CGPoint(x: 1.5, y: 22.5))
        path.addLine(to: CGPoint(x: 20, y: 22.5))
        path.addQuadCurve(to: CGPoint(x: 22.5, y: 20), control: CGPoint(x: 22.5, y: 22.5))
      }.stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
      Text("LIVE").font(.system(size: 10, weight: .black)).tracking(-0.2).fixedSize().offset(y: 2)
    }.frame(width: 24, height: 24).accessibilityElement(children: .combine)
  }
}

struct FeedBar: View {
  @Environment(Demo.self) private var demo
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var selected: FeedNavigation.Item = .home
  @Namespace private var selection
  @Environment(\.dynamicTypeSize) private var textSize
  let music: Bool
  let wide: Bool
  // NavBar.glassBar blends the user accent 40% toward foreground ink.
  private var lit: Color {
    demo.colour(.selected, Color(rgb: demo.palette.seed).mix(with: .white, by: 0.40))
  }

  private var items: [FeedNavigation.Item] { demo.navigation.visibleItems(music: music) }
  private func asset(_ item: FeedNavigation.Item) -> String {
    if item == .discover { return "nav_explore" }
    return "nav_" + item.glyph + (selected == item ? "_on" : "_off")
  }

  var body: some View {
    HStack(spacing: 0) {
      ForEach(items, id: \.self) { item in
        Button {
          if item != .create {
            withAnimation(reduceMotion ? nil : .snappy) { selected = item }
          }
        } label: {
          Group {
            if item == .create {
              create
            } else {
              VStack(spacing: 1) {
                Image(resource: asset(item)).renderingMode(.template).resizable()
                  .scaledToFit().frame(width: wide ? 30 : 26, height: wide ? 30 : 26)
                if !textSize.isAccessibilitySize {
                  Text(item.rawValue).font(wide ? .caption : .caption2).fontWeight(.medium)
                    .lineLimit(1).minimumScaleFactor(0.75)
                }
              }.foregroundStyle(
                selected == item ? lit : demo.colour(.nav, Color.white.opacity(0.86)))
            }
          }
          .frame(maxWidth: .infinity).frame(height: wide ? 56 : 48).contentShape(Rectangle())
          .background {
            if selected == item {
              Capsule().fill(lit.opacity(0.16))
                .matchedGeometryEffect(id: "tab", in: selection)
            }
          }
        }.buttonStyle(FeedPress(look: demo.p.look))
          .disabled(item == .create)
          .accessibilityLabel(item.rawValue)
          .accessibilityShowsLargeContentViewer { Text(item.rawValue) }
          .accessibilityAddTraits(selected == item ? .isSelected : [])
      }
    }
    .padding(4)
    .glassEffect(
      .regular.tint(Color(rgb: demo.palette.seed).opacity(0.14)).interactive(), in: .capsule
    )
    .onChange(of: items) { if !items.contains(selected) { selected = .home } }
  }

  // The Android reference uses a solid tinted 48 x 34 action inside the bar.
  private var create: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 12, style: .circular).fill(demo.control)
      Path { path in
        path.move(to: CGPoint(x: 17.5, y: 17))
        path.addLine(to: CGPoint(x: 30.5, y: 17))
        path.move(to: CGPoint(x: 24, y: 10.5))
        path.addLine(to: CGPoint(x: 24, y: 23.5))
      }.stroke(
        demo.controlInk, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
    }.frame(width: 48, height: 34)
  }
}
#endif
