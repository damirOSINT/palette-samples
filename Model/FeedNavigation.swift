// Feed tabs are supplied in display order. Country is not a source of availability.
struct FeedNavigation: Equatable {
  enum Tab: String, CaseIterable {
    case community = "Сообщество"
    case following = "Подписки"
    case forYou = "Для вас"
  }
  enum Item: String {
    case home = "Главная"
    case music = "Музыка"
    case discover = "Discover"
    case friends = "Друзья"
    case create = "Создать"
    case inbox = "Входящие"
    case profile = "Профиль"
    var glyph: String {
      switch self {
      case .home: "home"
      case .music: "music"
      case .friends: "friends"
      case .discover: "explore"
      case .inbox: "inbox"
      case .profile: "profile"
      case .create: ""
      }
    }
  }

  let tabs: [Tab]
  let items: [Item]

  init(tabs: [Tab], items: [Item]) {
    self.tabs = tabs.reduce(into: []) { if !$0.contains($1) { $0.append($1) } }
    self.items = items.reduce(into: []) { if !$0.contains($1) { $0.append($1) } }
  }

  static let reference = FeedNavigation(
    tabs: [.community, .following, .forYou],
    items: [.home, .discover, .create, .inbox, .profile])

  func visibleItems(music: Bool) -> [Item] {
    var visible = items
    if music, visible.count > 1, [.discover, .friends].contains(visible[1]),
      !visible.contains(.music)
    {
      visible[1] = .music
    }
    return visible
  }
  func active(_ selection: Tab) -> Tab? {
    if tabs.contains(selection) { return selection }
    return tabs.contains(.forYou) ? .forYou : tabs.first
  }
}
