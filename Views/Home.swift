#if os(iOS)
import SwiftUI

struct SectionLink: Identifiable {
  let title: String
  var id: String { title }
}
extension Color {
  init(rgb: Int) {
    self.init(
      red: Double(rgb >> 16) / 255, green: Double((rgb >> 8) & 255) / 255,
      blue: Double(rgb & 255) / 255)
  }
}

struct Home: View {
  @Environment(\.dismiss) private var dismiss
  @Environment(\.isPresented) private var isPresented
  @Environment(Demo.self) private var demo
  private var palette: Palette { demo.palette }
  @State private var page: SectionLink?
  @State private var closed = false
  @State private var searching = false
  @State private var query = ""
  @FocusState private var focus: Bool
  @State private var showFeed = false
  private func open(_ name: String) {
    if name == "Лента" { showFeed = true } else { page = SectionLink(title: name) }
  }
  private func art(_ name: String, _ width: CGFloat) -> some View {
    Image(resource: name).resizable().scaledToFit().frame(width: width).accessibilityHidden(true)
  }
  var body: some View {
    Group {
      if closed {
        Button("Открыть настройки MargyT") { closed = false }.buttonStyle(.glass)
      } else {
        GeometryReader { proxy in
          let split = proxy.size.width >= 744 && !textSize.isAccessibilitySize
          let gutter: CGFloat = split ? 24 : 16
          ScrollView {
            VStack(spacing: split ? 16 : 8) {
              hero(split: split, gutter: gutter)
              if searching {
                TextField("Поиск", text: $query).focused($focus).padding().glassEffect(
                  .regular, in: .capsule)

              }
              if !query.isEmpty {
                searchResults
              } else if split {
                HStack(alignment: .top, spacing: 20) {
                  VStack(spacing: 14) {
                    controls
                    footer
                  }.frame(maxWidth: .infinity)
                  sections.frame(maxWidth: .infinity)
                }
              } else {
                controls
                sections
                footer
              }
            }.padding(.horizontal, gutter).padding(.bottom, 36)
              .frame(maxWidth: split ? 1160 : .infinity)
              .frame(maxWidth: .infinity)
          }.scrollDismissesKeyboard(.interactively)
        }
      }
    }.sheet(item: $page) { Details(link: $0) }
      .fullScreenCover(isPresented: $showFeed) { FeedPage() }
      .background(demo.canvas, ignoresSafeAreaEdges: .all)
  }
  @Environment(\.dynamicTypeSize) private var textSize
  private var controls: some View {
    VStack(spacing: 8) {
      if !demo.p.bannerClosed { support }
      HStack(spacing: 8) {
        quick(0, "ghost")
        quick(1, "fast")
      }
      HStack(spacing: 8) {
        quick(2, "sponsor")
        quick(3, "motion")
      }
      appearance
    }
  }
  private var searchResults: some View {
    let hits = Menu.results(query)
    return VStack(spacing: 4) {
      if hits.isEmpty { ContentUnavailableView.search(text: query) }
      ForEach(hits, id: \.self) { name in
        if Menu.quick.contains(name) {
          Toggle(name, isOn: demo.flag(name)).padding()
        } else {
          Button(name) { open(name) }.frame(maxWidth: .infinity, alignment: .leading).padding()
        }
      }
    }.frame(maxWidth: 620)
  }
  private func hero(split: Bool, gutter: CGFloat) -> some View {
    VStack(spacing: 0) {
      GlassEffectContainer(spacing: 4) {
        HStack(spacing: 6) {
          Button {
            if searching {
              query = ""
              searching = false
            } else if isPresented {
              dismiss()
            } else {
              closed = true
            }
          } label: {
            art("back", 22).frame(width: 44, height: 44)
          }.accessibilityLabel("Назад").pill(palette.pill)
          Button {
            open("Профиль")
          } label: {
            HStack(spacing: 5) {
              art("user", 28)
              Text("Brutal").lineLimit(1).minimumScaleFactor(0.7)
              Spacer(minLength: 0)
            }
            .padding(.horizontal, 7).frame(height: 44).background(alignment: .trailing) {
              art("profile", 37).opacity(0.3)
            }
          }.frame(maxWidth: split ? 200 : .infinity).pill(palette.pill)
          if split { Spacer(minLength: 12) }
          Button {
            open("Марги-коины")
          } label: {
            HStack(spacing: 5) {
              art("coin", 25)
              Text("0")
            }.padding(.horizontal, 10).frame(height: 44)
          }.pill(palette.pill)
          Button {
            open("Почта")
          } label: {
            art("mail", 23).frame(width: 44, height: 44)
          }.accessibilityLabel("Почта").pill(palette.pill)
          Button {
            searching.toggle()
            query = ""
            focus = searching
          } label: {
            art("search", 24).frame(width: 44, height: 44)
          }.accessibilityLabel("Поиск").keyboardShortcut("f", modifiers: .command).pill(
            palette.pill)
        }.font(.subheadline.weight(.semibold))
      }
      Text("MargyT").font(.system(.largeTitle, design: .default, weight: .medium)).padding(.top, 18)
      Text("v2.5.2").font(.subheadline).padding(.bottom, 18)
      GeometryReader { geo in
        let unit = (geo.size.width - 16) / 3.55
        HStack(spacing: 8) {
          resource(
            "Канал", "channel", "https://t.me/margymods", palette.harmonic(18, 38, 30), unit * 1.55)
          resource(
            "Форум", "forum", "https://t.me/margeletforum", palette.harmonic(-24, 34, 48), unit)
          resource(
            "Исходники", "source", "https://git.narez.xyz/narezany/MargyT",
            palette.harmonic(44, 42, 84), unit)
        }
      }.frame(height: 86)
    }.padding(.top, 12).foregroundStyle(.white).background {
      Color(rgb: palette.hero).overlay {
        Image(resource: "clouds").resizable().scaledToFill().accessibilityHidden(true)
      }
      .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 36, bottomTrailingRadius: 36))
      .padding(.horizontal, -gutter).padding(.bottom, 43).ignoresSafeArea(edges: .top)
    }.padding(.bottom, 8)
  }
  private func resource(_ label: String, _ icon: String, _ url: String, _ bg: Int, _ w: CGFloat)
    -> some View
  {
    let wide = icon == "channel"
    return Link(destination: URL(string: url)!) {
      // SettingsActivity.headerLink uses edge anchors, not proportional offsets.
      Text(label).font(wide ? .headline : .caption.bold()).lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(.leading, wide ? 16 : 0)
        .padding(.trailing, wide ? min(76, w * 0.49) : 0)
        .padding(.bottom, wide ? 0 : 9)
        .frame(width: w, height: 86, alignment: wide ? .leading : .bottom)
        .foregroundStyle(Color(rgb: Palette.ink(bg)))
        .background(alignment: wide ? .trailing : .top) {
          art(icon, wide ? min(72, w * 0.5) : 54)
            .rotationEffect(.degrees(wide ? -6 : 0))
            .padding(.trailing, wide ? 4 : 0)
            .padding(.top, wide ? 0 : 6)
        }.surface(bg)
    }.buttonStyle(.plain).hoverEffect(.highlight)
  }
  private var support: some View {
    VStack(spacing: 14) {
      HStack(spacing: 12) {
        Image(resource: "supporter").renderingMode(.template).resizable().scaledToFit()
          .foregroundStyle(
            demo.tint
          ).frame(width: 30, height: 30).padding(12).background(
            demo.tint.opacity(0.3), in: Circle()
          )
          .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: 4) {
          Text("Значок за поддержку").font(.headline).foregroundStyle(demo.ink)
          Text(Design.support).font(.subheadline).foregroundStyle(demo.secondaryInk).fixedSize(
            horizontal: false, vertical: true)
        }
        Button {
          demo.p.bannerClosed = true
        } label: {
          Image(systemName: "xmark").frame(width: 44, height: 44).contentShape(Rectangle())
        }.padding(.horizontal, -6).accessibilityLabel("Закрыть баннер поддержки")
      }
      Button {
        open("Поддержать")
      } label: {
        Text("Поддержать").foregroundStyle(Color(rgb: palette.onPrimary)).frame(maxWidth: .infinity)
      }.buttonStyle(.glassProminent).controlSize(.large)
    }.padding(16).background(
      LinearGradient(
        colors: [demo.tint.opacity(0.32), demo.tint.opacity(0.1)], startPoint: .topLeading,
        endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 24))
  }
  private func quick(_ index: Int, _ glyph: String) -> some View {
    let key = Menu.quick[index]
    let on = demo.p.switches.contains(key)
    return ZStack(alignment: .bottomTrailing) {
      Image(resource: glyph).renderingMode(.template).resizable().frame(width: 84, height: 84)
        .offset(x: 4, y: 12)
      VStack(alignment: .leading, spacing: 4) {
        HStack {
          if index == 2 {
            art("gear", 18).padding(6).background(
              .black.opacity(0.8), in: RoundedRectangle(cornerRadius: 9))
          }
          Spacer()
          Toggle(key, isOn: demo.flag(key)).labelsHidden().toggleStyle(
            SwitchToggleStyle(tint: demo.colour(.switches, Color(rgb: palette.pill)))
          )
          .accessibilityIdentifier("quick." + key)
        }
        Spacer(minLength: 6)
        Text(key).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.76)
      }.padding(13)
    }.frame(maxWidth: .infinity, minHeight: 96).foregroundStyle(on ? Color.black : demo.ink)
      .surface(on ? palette.harmonic(0, 42, 83) : palette.surface)
  }
  private var appearance: some View {
    Button {
      open("Оформление")
    } label: {
      HStack(spacing: 10) {
        Image(resource: "type").renderingMode(.template).resizable().frame(width: 64, height: 64)
          .foregroundStyle(demo.tint).overlay { Text("Aa").font(demo.p.look.font.face(.headline)) }
        VStack(alignment: .leading, spacing: 9) {
          Text("Оформление").font(.headline)
          HStack(spacing: 6) {
            ForEach([-42, -20, 0, 20, 44], id: \.self) { angle in
              Circle().fill(Color(rgb: palette.harmonic(Double(angle), 42, 72))).frame(
                maxWidth: 26, maxHeight: 26)
            }
          }
        }
        Spacer(minLength: 0)
        Image(resource: "sun").renderingMode(.template).resizable().frame(width: 24, height: 24)
          .foregroundStyle(demo.tint)
      }.padding(14).foregroundStyle(demo.ink).surface(palette.surface)
    }.buttonStyle(.plain)
      .padding(.top, 4)
  }
  private var sections: some View {
    VStack(spacing: 8) {
      Text("Разделы").font(.headline).frame(maxWidth: .infinity, alignment: .leading).padding(
        .vertical, 8)
      HStack(spacing: 8) {
        tile("Профиль", "profile", palette.harmonic(-8, 36, 78), 8)
        VStack(spacing: 8) {
          tile("Лента", "feed", palette.harmonic(26, 38, 84), -14)
          tile("Защита входа", "lock", palette.harmonic(-34, 36, 44), 14)
        }
      }
      tile("Антивыгорание", "burn", palette.harmonic(14, 42, 86))
      HStack(spacing: 8) {
        tile("Серии", "streaks", palette.harmonic(-22, 34, 30), 14)
        tile("Уведомления", "bell", palette.harmonic(40, 38, 48), -12)
      }
      HStack(spacing: 8) {
        tile("Регион", "globe", palette.harmonic(-42, 36, 46), -10)
        tile("Значок приложения", "fan", palette.harmonic(20, 38, 84))
      }
      tile("Плагины", "plugin", palette.harmonic(-14, 28, 27), -12)
      tile("Смешнявки", "tilcayo_run", palette.harmonic(32, 38, 82))
    }.buttonStyle(.plain)
  }
  private var footer: some View {
    VStack(spacing: 8) {
      Button {
        open("Благодарности")
      } label: {
        HStack {
          art("heart", 22)
          Text("Благодарности")
          Spacer()
        }.padding().foregroundStyle(.primary).surface(palette.surface)
      }
      Button {
        open("О проекте")
      } label: {
        HStack {
          VStack(alignment: .leading) {
            Text("MargyT 2.5.2")
            Text("re³MargyT").font(.caption)
          }
          Spacer()
          Text("Проверить").foregroundStyle(Color(rgb: palette.onPrimary)).padding(10).background(
            demo.tint, in: Capsule())
        }.padding().foregroundStyle(.primary).surface(palette.surface)
      }
      HStack {
        Text("Экспорт настроек")
        Spacer()
        Text("Импорт настроек")
      }.font(.footnote).foregroundStyle(.secondary).padding()
    }.buttonStyle(.plain)
  }
  private func tile(_ title: String, _ icon: String, _ bg: Int, _ angle: Double = 0)
    -> some View
  {
    let wide = ["burn", "plugin", "tilcayo_run"].contains(icon)
    let height: CGFloat = icon == "profile" ? 196 : (wide ? 84 : 94)
    let placement = TileArtwork.placement(icon)
    return Button {
      open(title)
    } label: {
      VStack(alignment: .leading, spacing: 6) {
        if icon == "profile" {
          art("supporter", 20).padding(5).background(
            .black.opacity(0.8), in: RoundedRectangle(cornerRadius: 9))
        }
        if icon == "globe" {
          Text(
            String(
              demo.p.country.unicodeScalars.compactMap { UnicodeScalar($0.value + 127397) }.map {
                Character($0)
              })
          ).font(.title3)
        }
        Text(icon == "fan" ? "Значок" : title).font(.subheadline.weight(.semibold)).lineLimit(1)
          .minimumScaleFactor(0.7)
      }.padding(14).frame(
        maxWidth: .infinity, minHeight: height,
        alignment: icon == "burn" ? .trailing : wide ? .leading : .bottomLeading
      )
      .background(alignment: placement.anchor) {
        if icon == "fan" {
          HStack {
            art("dotted", 25).clipShape(RoundedRectangle(cornerRadius: 7)).rotationEffect(
              .degrees(-8))
            Spacer()
            art("grafiti", 36).clipShape(RoundedRectangle(cornerRadius: 10)).rotationEffect(
              .degrees(11))
            Spacer()
            art(demo.p.icon, 46).clipShape(RoundedRectangle(cornerRadius: 13))
          }.padding(.horizontal, 8).offset(y: -13)
        } else {
          art(icon, placement.width).fixedSize().rotationEffect(.degrees(angle))
            .offset(x: placement.x, y: placement.y)
        }
      }.foregroundStyle(Color(rgb: Palette.ink(bg))).surface(bg)
    }.hoverEffect(.highlight).accessibilityIdentifier("open." + title)
  }
}
// Source positions from SettingsActivity.bento, regionTile and md3WideTile.
private enum TileArtwork {
  static func placement(_ icon: String) -> (
    anchor: Alignment, width: CGFloat, x: CGFloat, y: CGFloat
  ) {
    switch icon {
    case "profile": return (.topTrailing, 146, 18, -12)
    case "feed": return (.trailing, 64, 2, 6)
    case "lock": return (.trailing, 86, 12, 4)
    case "burn": return (.leading, 150, 8, 24)
    case "streaks": return (.trailing, 96, 10, 0)
    case "bell": return (.topLeading, 84, 2, 2)
    case "globe": return (.bottomTrailing, 86, 10, 18)
    case "tilcayo_run": return (.trailing, 66, -18, 0)
    default: return (.trailing, 84, -4, 0)
    }
  }
}
extension View {
  fileprivate func pill(_ tone: Int) -> some View {
    buttonStyle(.plain).glassEffect(
      .regular.tint(Color(rgb: tone).opacity(0.8)).interactive(), in: .capsule)
  }
  fileprivate func surface(_ hex: Int) -> some View {
    let shape = RoundedRectangle(cornerRadius: 23, style: .continuous)
    return clipShape(shape).glassEffect(
      .regular.tint(Color(rgb: hex).opacity(0.91)).interactive(), in: shape)
  }
}
#endif
