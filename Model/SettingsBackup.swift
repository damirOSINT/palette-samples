import Foundation

// Explicit list for the iOS file format. Never serialize the entire app session.
struct SettingsBackup: Codable {
  static let limit = 512 * 1024
  let version: Int
  let dark: Bool
  let accent: String
  let appearance: Appearance
  let icon: String
  let feed: FeedOptions
  let switches: Set<String>
  let country: String
  let favorites: Set<String>

  init(_ p: Preferences) {
    version = 1
    dark = p.dark
    accent = p.accent
    appearance = p.look
    icon = p.icon
    feed = p.currentFeed
    switches = p.switches.intersection(Self.knownSwitches)
    country = p.country
    favorites = p.favorites
  }

  private static let knownSwitches = Set(Menu.quick + Menu.samples.filter {
    $0.key != "Лента"
  }.values.flatMap { $0 })

  static func review(_ data: Data, current: Preferences) throws -> Review {
    guard data.count <= limit else { throw CocoaError(.fileReadTooLarge) }
    let file = try JSONDecoder().decode(Self.self, from: data)
    var checked = file.feed
    checked.normalize()
    guard file.version == 1, file.feed == checked, file.feed.words.valid,
      Menu.iconNames.contains(file.icon), Palette.seeds.contains(where: { $0.name == file.accent }),
      file.appearance.light.valid, file.appearance.dark.valid,
      file.switches.isSubset(of: knownSwitches),
      file.country.isEmpty || Countries.codes.contains(file.country),
      file.favorites.isSubset(of: Countries.codes)
    else { throw CocoaError(.fileReadCorruptFile) }

    var next = current
    var changes: [String] = []
    if file.dark != current.dark || file.accent != current.accent || file.appearance != current.look {
      changes.append("Оформление")
      next.dark = file.dark
      next.accent = file.accent
      next.look = file.appearance
    }
    if file.icon != current.icon {
      changes.append("Значок приложения")
      next.icon = file.icon
    }
    if file.feed != current.currentFeed {
      changes.append("Лента")
      next.currentFeed = file.feed
    }
    if file.switches != current.switches.intersection(knownSwitches) {
      changes.append("Переключатели")
      next.switches.subtract(knownSwitches)
      next.switches.formUnion(file.switches)
    }
    if file.country != current.country || file.favorites != current.favorites {
      changes.append("Регион")
      next.country = file.country
      next.favorites = file.favorites
    }
    return Review(settings: next, changes: changes)
  }

  struct Review {
    let settings: Preferences
    let changes: [String]
  }
}
