import Foundation

struct Preferences: Codable, Equatable {
  var dark = true
  var accent = "Розовый"
  var country = "US"
  var favorites: Set<String> = []
  var switches: Set<String> = ["Быстрый режим", "Спонсор-блок"]
  var icon = "classic"
  var bannerClosed = false
  var feed: FeedOptions?
  var appearance: Appearance?
}

enum Menu {
  static let quick = ["Призрак", "Быстрый режим", "Спонсор-блок", "Укачивание"]
  static let groups = [
    ["Оформление", "Значок приложения"],
    ["Лента", "Регион", "Защита входа", "Антивыгорание"],
    ["Серии", "Уведомления", "Плагины"],
    ["Смешнявки", "Благодарности"],
  ]
  static let samples = [
    "Лента": FeedOptions.terms,
    "Уведомления": ["Сообщения", "Промоуведомления"],
    "Быстрый режим": ["Быстрый режим"],
    "Антивыгорание": ["Антивыгорание"],
    "Серии": ["Серии"],
    "Защита входа": ["Защита входа"],
    "Смешнявки": ["Бегающие тилкайо", "Лаги", "Без рекомендаций"],
  ]
  static let iconNames = ["classic", "material3", "shine", "vicecity", "doodle"]
  static func results(_ query: String) -> [String] {
    let extra = [
      "Регион": "страна", "Значок приложения": "иконка",
      "Оформление":
        "тема цвет стиль Liquid Glass AMOLED шрифт аватарки анимации нижняя панель палитра пресеты",
      "Профиль": "аккаунт значки градиент",
      "О проекте": "версия сброс",
    ]
    return (["Профиль", "О проекте"] + quick + groups.flatMap { $0 }).filter { name in
      let words = (samples[name] ?? []).joined(separator: " ")
      return matches([name, extra[name] ?? "", words].joined(separator: " "), query)
    }
  }
}
func matches(_ text: String, _ query: String) -> Bool {
  let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
  return q.isEmpty || text.localizedCaseInsensitiveContains(q)
}

enum Countries {
  static let russian = Locale(identifier: "ru_RU")
  static func title(_ code: String) -> String {
    code.isEmpty ? "Авто" : russian.localizedString(forRegionCode: code) ?? code
  }
  static let codes = Locale.Region.isoRegions.map(\.identifier).filter {
    $0.count == 2 && $0.allSatisfy(\.isLetter)
  }.sorted { title($0) < title($1) }
}
