#if os(iOS)
import SwiftUI
import UIKit

enum Design {
  static let accents = Palette.seeds.map(\.name)
  static func color(_ p: Preferences) -> Color { Color(rgb: Palette(p).primary) }
  static let support =
    "От 250 ₽ или 300 ⭐: значок, рамка профиля только для поддержавших, градиент на ник и закрытый чат."
}

@Observable @MainActor
final class Demo {
  var navigation = FeedNavigation.reference
  static let key = "margyt.md3.preview.2"
  var p: Preferences {
    didSet {
      #if DEBUG && targetEnvironment(simulator)
        if ProcessInfo.processInfo.arguments.contains(where: { $0.hasPrefix("--preview-") }) {
          return
        }
      #endif
      if let data = try? JSONEncoder().encode(p) {
        UserDefaults.standard.set(data, forKey: Self.key)
      }
    }
  }
  init() {
    p =
      UserDefaults.standard.data(forKey: Self.key).flatMap {
        try? JSONDecoder().decode(Preferences.self, from: $0)
      } ?? Preferences()
    #if DEBUG && targetEnvironment(simulator)
      let args = ProcessInfo.processInfo.arguments
      if args.contains("--preview-HomeMint") {
        p.accent = "Мята"
        p.dark = false
      } else if args.contains("--preview-FeedMint") {
        p.accent = "Мята"
      } else if args.contains("--preview-Feed") || args.contains("--preview-Home") {
        p = Preferences()
        p.dark = true
        if let index = args.firstIndex(of: "--palette"),
          args.indices.contains(index + 1), Design.accents.contains(args[index + 1])
        {
          p.accent = args[index + 1]
        }
      }
      if args.contains("--light") {
        p.dark = false
        p.colours = ThemeColours(preset: .blue)
        p.look.avatar = .rounded
      }
      if args.contains("--black") {
        p.dark = true
        p.look.amoled = true
        p.selectAccent("Мята")
        p.look.avatar = .cookie
      }
      if args.contains("--vice") {
        p.dark = true
        p.colours = ThemeColours(preset: .vice)
        p.look.avatar = .clover
        p.look.font = .nunito
      }
      if args.contains("--custom") {
        p.selectAccent("Мята")
        p.look.avatar = .heart
        p.look.font = .serif
        p.colours[.selected] = 0x8dd1b0
        p.colours[.profile] = 0x8dd1b0
        p.colours[.nickname] = 0x8dd1b0
      }
      if ProcessInfo.processInfo.arguments.contains("--preview-banner-closed") {
        p.bannerClosed = true
      }
    #endif
  }
  var palette: Palette { Palette(p) }
  var tint: Color { Color(rgb: palette.primary) }
  func flag(_ name: String) -> Binding<Bool> {
    Binding(
      get: { self.p.switches.contains(name) },
      set: { on in
        if on { self.p.switches.insert(name) } else { self.p.switches.remove(name) }
      })
  }
}

/// Use this as a sheet in the host app. The standalone app shares this entry point.
public struct MargySettingsView: View {
  @State private var demo = Demo()
  public init() {}
  public var body: some View {
    Group {
      #if DEBUG && targetEnvironment(simulator)
        if ProcessInfo.processInfo.arguments.contains("--preview-Feed") {
          FeedScene(portraitStill: true)
        } else if ProcessInfo.processInfo.arguments.contains(where: {
          ["--preview-Video", "--preview-FeedMint"].contains($0)
        }) {
          FeedScene()
        } else if ProcessInfo.processInfo.arguments.contains("--preview-Appearance") {
          Details(link: SectionLink(title: "Оформление"))
        } else if ProcessInfo.processInfo.arguments.contains("--preview-Options") {
          ScrollViewReader { reader in
            Details(link: SectionLink(title: "Оформление"))
              .task {
                try? await Task.sleep(for: .seconds(2))
                reader.scrollTo("appearance.end", anchor: .bottom)
              }
          }
        } else if ProcessInfo.processInfo.arguments.contains("--preview-Colours") {
          NavigationStack { ColourEditor() }
        } else if ProcessInfo.processInfo.arguments.contains("--preview-Icons") {
          Details(link: SectionLink(title: "Значок приложения"))
        } else if ProcessInfo.processInfo.arguments.contains("--preview-FeedSettings") {
          FeedPage()
        } else {
          Home()
        }
      #else
        Home()
      #endif
    }
    #if DEBUG && targetEnvironment(simulator)
    .transformEnvironment(\.dynamicTypeSize) { size in
      if ProcessInfo.processInfo.arguments.contains("--large-type") { size = .accessibility3 }
    }
    #endif
    .font(.system(.body, design: .default))
    .environment(demo)
    .tint(demo.tint)
    .toggleStyle(SwitchToggleStyle(tint: demo.colour(.switches, demo.tint)))
    .preferredColorScheme(demo.p.dark ? .dark : .light)
    .environment(\.locale, Locale(identifier: "ru_RU"))
  }
}
@MainActor
@objc(MargyUIBridge)
public final class MargyUIBridge: NSObject {
  @objc public static func makeSettingsController() -> UIViewController {
    UIHostingController(rootView: MargySettingsView())
  }
}

extension Image {
  init(resource name: String, type: String = "png") {
    guard let path = Bundle.module.path(forResource: name, ofType: type),
      let image = UIImage(contentsOfFile: path)
    else {
      assertionFailure("Cannot load bundled resource: \(name).\(type)")
      self.init(systemName: "photo")
      return
    }
    self.init(uiImage: image)
  }
}
#endif
