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

// Local illustration of the Android repost layout, without a live user session.
struct FeedScene: View {
  @Environment(Demo.self) private var demo
  @Environment(\.dismiss) private var dismiss
  @State private var paused = false
  @State private var showControls = false
  @Environment(\.dynamicTypeSize) private var textSize
  @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
  @Environment(\.accessibilityReduceTransparency) private var solidBackgrounds
  private var largeText: Bool { textSize.isAccessibilitySize }
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var following = false
  @State private var liked = false
  @State private var saved = false
  @State private var activeTab: FeedNavigation.Tab = .forYou
  var embedded = false
  var portraitStill = false
  private var creator: Image {
    portraitStill ? Image(resource: "Maskx", type: "jpg") : Image(resource: "dingus21")
  }

  private var options: FeedOptions { demo.p.currentFeed }
  var body: some View {
    GeometryReader { geo in
      let compact = geo.size.height < 625
      let wide = !embedded && geo.size.width >= 680
      let margin: CGFloat = wide ? 28 : 12
      VStack(spacing: 0) {
        header(wide: wide).shadow(color: .black.opacity(0.42), radius: 2, y: 1).padding(
          .horizontal, margin - 6)
        Spacer(minLength: 0)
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
          .bottom, compact ? 8 : 18)
        FeedBar(music: options.music, wide: wide)
          .frame(maxWidth: wide ? min(720, geo.size.width * 0.80) : .infinity)
          .padding(.horizontal, 7).padding(.bottom, embedded ? 16 : (wide ? 8 : -3))
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background {
        if portraitStill {
          GeometryReader { frame in
            Image(resource: "GubbyPortrait", type: "jpg").resizable().scaledToFill()
              .frame(width: frame.size.width, height: frame.size.height)
              .clipped()
              .overlay {
                LinearGradient(
                  stops: [
                    .init(color: .black.opacity(0.48), location: 0),
                    .init(color: .clear, location: 0.18),
                    .init(color: .clear, location: 0.64),
                    .init(color: .black.opacity(0.55), location: 1),
                  ], startPoint: .top, endPoint: .bottom)
              }
          }.ignoresSafeArea().contentShape(Rectangle())
            .onTapGesture { showControls.toggle() }
            .accessibilityHidden(true)
        } else {
          FeedClip(paused: paused)
            .ignoresSafeArea(edges: embedded ? [] : .all)
            .contentShape(Rectangle())
            .onTapGesture { paused.toggle() }
            .accessibilityLabel(paused ? "Воспроизвести видео" : "Приостановить видео")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { paused.toggle() }
            .overlay {
              if paused {
                Image(systemName: "play.fill").font(.largeTitle).opacity(0.8)
                  .shadow(radius: 3).allowsHitTesting(false)
              }
            }
        }
      }
    }
    .foregroundStyle(.white).environment(\.colorScheme, .dark)
    .statusBarHidden(options.fullscreen && !embedded)
    .contentShape(Rectangle())
    .simultaneousGesture(
      DragGesture(minimumDistance: 24).onEnded { drag in
        if !embedded && !largeText && drag.translation.height > 70
          && drag.translation.height > abs(drag.translation.width)
        {
          dismiss()
        }
      }
    )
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

  private var caption: some View {
    VStack(alignment: .leading, spacing: 7) {
      if !options.simple {
        Repost(author: .narezany)
      }
      Text(portraitStill ? "Maskx_Shorts" : "dingus21").font(demo.p.look.font.face(.headline))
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
          following.toggle()
        } label: {
          ProfilePicture(image: creator, side: 42, border: true)
            .overlay(alignment: .bottom) {
              Image(systemName: following ? "checkmark" : "plus").font(
                .system(size: 13, weight: .bold)
              )
              .foregroundStyle(demo.controlInk)
              .frame(width: 22, height: 22).background(demo.control, in: Circle())
              .symbolEffect(
                .bounce, options: .nonRepeating,
                value: demo.p.look.bounce && !reduceMotion && following
              )
              .offset(y: 10)
            }.padding(.bottom, 10).frame(width: 44).contentShape(Rectangle())
        }.accessibilityLabel(following ? "Отписаться" : "Подписаться")
      }
      Button {
        liked.toggle()
      } label: {
        action("feed_like", liked ? "498" : "497", active: liked)
      }.accessibilityLabel(liked ? "Убрать отметку Нравится" : "Нравится")
        .accessibilityValue(liked ? "498" : "497")
      action("comments", "51").accessibilityElement(children: .ignore).accessibilityLabel(
        "Комментарии"
      ).accessibilityValue("51")
      Button {
        saved.toggle()
      } label: {
        action("feed_save", saved ? "93" : "92", active: saved)
      }.accessibilityLabel(saved ? "Убрать из избранного" : "В избранное")
        .accessibilityValue(saved ? "93" : "92")
      action("feed_share", "69").accessibilityElement(children: .ignore).accessibilityLabel(
        "Поделились"
      ).accessibilityValue("69")
      if options.dislike { Image(systemName: "hand.thumbsdown.fill").font(.title2) }
      if !options.simple {
        creator.resizable().scaledToFill().frame(width: 38, height: 38)
          .clipShape(Circle()).overlay(Circle().stroke(.black.opacity(0.55), lineWidth: 3))
      }
    }.buttonStyle(FeedPress(look: demo.p.look)).frame(width: largeText ? 78 : 48)
  }

  private func action(_ symbol: String, _ count: String, active: Bool = false) -> some View {
    let size: CGFloat = options.simple ? 27 : 36
    return VStack(spacing: 0) {
      if symbol == "comments" {
        FeedBubble().frame(width: size, height: size).accessibilityLabel("Комментарии")
      } else {
        Image(resource: active ? symbol + "_active" : symbol).resizable().scaledToFit()
          .frame(width: size, height: size)
      }
      Text(count).font(.caption.weight(.medium)).lineLimit(1).minimumScaleFactor(0.75)
    }.frame(minWidth: 44, minHeight: 44)
  }
}

// Rounded speech bubble with three holes, matching the Android reference.
private struct FeedBubble: View {
  var body: some View {
    Canvas { context, size in
      let r = size.width / 36
      context.scaleBy(x: r, y: r)
      context.fill(Path(ellipseIn: CGRect(x: 3, y: 4, width: 30, height: 26)), with: .color(.white))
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
