#if os(iOS)
import SwiftUI
import UIKit

struct AppearanceSettings: View {
  @Environment(Demo.self) private var demo
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var showFeed = false
  @State private var confirmReset = false

  var body: some View {
    @Bindable var model = demo
    Section {
      VStack(spacing: 0) {
        HStack {
          Text("Форма аватарок")
          Spacer()
          Text(demo.p.look.avatar.rawValue).font(.subheadline).foregroundStyle(demo.secondaryInk)
        }
        ScrollView(.horizontal) {
          HStack(spacing: 10) {
            ForEach(AvatarForm.allCases, id: \.self) { shape in
              let selected = demo.p.look.avatar == shape
              Button {
                demo.p.look.avatar = shape
              } label: {
                AvatarOutline(form: shape).fill(selected ? demo.tint : demo.secondaryInk)
                  .frame(width: 33, height: 33).frame(width: 48, height: 48)
                  .background(
                    selected ? demo.tint.opacity(0.18) : .clear,
                    in: RoundedRectangle(cornerRadius: 13)
                  )
                  .contentShape(Rectangle())
              }.buttonStyle(.plain).accessibilityLabel(shape.rawValue)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
          }.padding(.vertical, 10)
        }.scrollIndicators(.hidden)
      }.padding(.top, 6)
      Toggle("Вращать форму", isOn: $model.p.look.spin)
        .disabled(reduceMotion || demo.p.look.avatar == .circle)
      Button {
        showFeed = true
      } label: {
        HStack {
          ProfilePicture(image: Image(resource: "Maskx", type: "jpg"), side: 38)
          Text("Открыть ленту").font(demo.p.look.font.face(.headline))
          Spacer()
          Image(systemName: "play.fill").font(.subheadline)
        }.contentShape(Rectangle())
      }.buttonStyle(.plain).fullScreenCover(isPresented: $showFeed) {
        FeedScene(portraitStill: true)
      }
    }
    .listRowBackground(Color(rgb: demo.palette.surface))
    .listRowSeparatorTint(demo.colour(.divider, demo.ink.opacity(0.14)))

    Section("Тема") {
      Picker("Тема", selection: $model.p.dark) {
        Text("Светлая").tag(false)
        Text("Тёмная").tag(true)
      }.pickerStyle(.segmented)
      Toggle("AMOLED", isOn: Binding(get: { demo.p.blackCanvas }, set: { demo.p.look.amoled = $0 }))
        .disabled(!demo.p.dark)
      Picker(
        "Готовая тема",
        selection: Binding<ThemePreset?>(
          get: { demo.p.colours.preset },
          set: { choice in
            demo.p.colours = ThemeColours(preset: choice)
          })
      ) {
        Text("Своя").tag(ThemePreset?.none)
        ForEach(ThemePreset.allCases, id: \.self) { preset in
          Text(preset.rawValue).tag(Optional(preset))
        }
      }
      ScrollView(.horizontal) {
        HStack(spacing: 3) {
          ForEach(Palette.seeds, id: \.name) { seed in
            let selected = seed.rgb == demo.palette.seed
            Button {
              demo.p.selectAccent(seed.name)
            } label: {
              Circle().fill(Color(rgb: seed.rgb)).frame(width: 32, height: 32)
                .overlay {
                  if selected {
                    Image(systemName: "checkmark").font(.subheadline.bold()).foregroundStyle(
                      Color(rgb: Palette.ink(seed.rgb)))
                  }
                }.frame(width: 44, height: 44).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityLabel(seed.name)
              .accessibilityAddTraits(selected ? .isSelected : [])
          }
        }
      }.scrollIndicators(.hidden)
      NavigationLink("Цвета элементов") { ColourEditor() }
    }.listRowBackground(Color(rgb: demo.palette.surface))
      .listRowSeparatorTint(demo.colour(.divider, demo.ink.opacity(0.14)))

    Section("Шрифт") {
      ScrollView(.horizontal) {
        HStack(spacing: 8) {
          ForEach(ContentFace.allCases, id: \.self) { face in
            let selected = face == demo.p.look.font
            Button {
              demo.p.look.font = face
            } label: {
              VStack(spacing: 6) {
                Text("Аа").font(face.face(.headline)).scaleEffect(1.35).padding(.vertical, 4)
                Text(face.rawValue).font(.caption)
              }.foregroundStyle(selected ? Color(rgb: demo.palette.onPrimary) : demo.ink)
                .frame(minWidth: 100).padding(10)
                .background(
                  selected ? demo.tint : demo.colour(.secondaryBackground, demo.canvasFallback),
                  in: RoundedRectangle(cornerRadius: 16))
            }.buttonStyle(.plain).accessibilityLabel(face.rawValue)
              .accessibilityAddTraits(selected ? .isSelected : [])
          }
        }
      }.scrollIndicators(.hidden)
      Text("Подписи в ленте").font(demo.p.look.font.face(.subheadline))
    }.listRowBackground(Color(rgb: demo.palette.surface))
    Section("Анимации интерфейса") {
      Toggle("Пружинящие кнопки", isOn: $model.p.look.spring)
      Toggle("«Подписаться» подпрыгивает", isOn: $model.p.look.bounce)
      Toggle("Плавное появление комментариев и чатов", isOn: $model.p.look.animateLists)
      if demo.p.look.spring || demo.p.look.animateLists {
        Picker("Сила", selection: $model.p.look.strength) {
          ForEach(PressStrength.allCases, id: \.self) { Text($0.rawValue).tag($0) }
        }
      }
    }.disabled(reduceMotion).listRowBackground(Color(rgb: demo.palette.surface))
    Section {
      NavigationLink("Значок приложения") { IconChoices() }
      Button("Сбросить оформление", role: .destructive) { confirmReset = true }.id("appearance.end")
        .confirmationDialog(
          "Сбросить обе палитры, шрифт, форму и анимации?", isPresented: $confirmReset,
          titleVisibility: .visible
        ) {
          Button("Сбросить оформление", role: .destructive) {
            demo.p.appearance = nil
            demo.p.accent = Preferences().accent
            demo.p.dark = true
            demo.p.icon = Preferences().icon
          }
        }
    }.listRowBackground(Color(rgb: demo.palette.surface))
  }
}

struct ColourEditor: View {
  @Environment(Demo.self) private var demo
  var body: some View {
    Form {
      Section {
        ForEach(ColourRole.allCases, id: \.self) { role in
          HStack {
            ColorPicker(selection: selection(role), supportsOpacity: false) {
              VStack(alignment: .leading, spacing: 3) {
                Text(role.rawValue)
                if let rgb = demo.p.colours[role] {
                  Text(String(format: "#%06X", rgb)).font(.caption.monospaced()).foregroundStyle(
                    .secondary)
                }
              }
            }
            if demo.p.colours[role] != nil {
              Button {
                demo.p.colours[role] = nil
              } label: {
                Image(systemName: "arrow.counterclockwise").frame(width: 44, height: 44)
              }.accessibilityLabel("Сбросить цвет — " + role.rawValue).buttonStyle(.borderless)
            }
          }.disabled(role == .background && demo.p.blackCanvas)
        }
      } header: {
        Text(demo.p.dark ? "Тёмная тема" : "Светлая тема")
      } footer: {
        if demo.p.blackCanvas { Text("При включённом AMOLED основной фон всегда чёрный.") }
      }
      Button("Сбросить цвета этой темы", role: .destructive) {
        demo.p.colours = ThemeColours(preset: demo.p.colours.preset)
      }.disabled(!demo.p.colours.edited)
    }.navigationTitle("Цвета элементов").navigationBarTitleDisplayMode(.inline)
  }

  private func selection(_ role: ColourRole) -> Binding<Color> {
    Binding(
      get: { demo.colour(role, fallback(role)) },
      set: { value in
        let ui = UIColor(value)
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
          let rgb = ui.cgColor.converted(to: space, intent: .defaultIntent, options: nil)?
            .components, rgb.count >= 3
        else { return }
        demo.p.colours[role] = rgb.prefix(3).reduce(0) {
          ($0 << 8) | Int((min(1, max(0, $1)) * 255).rounded())
        }
      })
  }
  private func fallback(_ role: ColourRole) -> Color {
    let palette = demo.palette
    switch role {
    case .accent: return Color(rgb: palette.seed)
    case .background, .secondaryBackground: return demo.canvasFallback
    case .surface: return Color(rgb: palette.surface)
    case .text: return demo.ink
    case .secondaryText: return demo.secondaryInk
    case .divider: return demo.ink.opacity(0.14)
    case .profile, .nickname, .nav: return .white
    case .selected: return Color(rgb: palette.seed).mix(with: .white, by: 0.4)
    case .switches, .control, .progress: return demo.tint
    }
  }
}

struct IconChoices: View {
  @Environment(Demo.self) private var demo
  var body: some View {
    Form {
      Section {
        ScrollView(.horizontal) {
          HStack(spacing: 12) {
            ForEach(Menu.iconNames, id: \.self) { icon in
              Button {
                demo.p.icon = icon
              } label: {
                VStack(spacing: 8) {
                  Image(resource: icon).resizable().frame(width: 76, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(
                      RoundedRectangle(cornerRadius: 18).stroke(
                        demo.p.icon == icon ? demo.tint : Color.clear, lineWidth: 3))
                  Text(icon.capitalized).font(.caption)
                }.padding(3)
              }.buttonStyle(.plain).accessibilityAddTraits(demo.p.icon == icon ? .isSelected : [])
            }
          }
        }.scrollIndicators(.hidden)
      }
    }.navigationTitle("Значок приложения").navigationBarTitleDisplayMode(.inline)
  }
}
#endif
