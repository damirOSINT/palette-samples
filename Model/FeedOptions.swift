import Foundation

// Source: MargyT 8eb71f5. UI state only. The feed of the host app is untouched.
struct FeedOptions: Codable, Equatable {
  enum Kind: Int, CaseIterable {
    case video, ad, live, photo, story, people
    var label: String { ["Видео", "Реклама", "LIVE", "Фото", "Истории", "Люди"][rawValue] }
    var rgb: Int { [0x3A2E5C, 0xE8A33D, 0xFE2C55, 0x2F9E8F, 0x7C5CD6, 0x4E7FD8][rawValue] }
  }
  static let order: [Kind] = [.video, .ad, .live, .video, .photo, .story, .people, .video]
  static let effects = [
    "Без эффекта", "Куб", "Глубина", "Стопка", "Отдаление", "Наклон", "Затухание",
  ]
  static let qualities = ["Авто", "Максимальное", "1080p", "720p", "540p", "Минимальное"]
  static let formats = ["Как в TikTok (1,2 тыс.)", "Полностью (1 234)", "Полностью до миллиона"]
  static let hours = [0, 6, 12, 24, 48, 72, 120, 168]
  static let agePoints = [1, 3, 7, 14, 22, 33, 50, 70, 96, 130, 160]
  static let modes = ["Басы", "Весь ритм"]
  static let powers = ["Слабо", "Средне", "Сильно"]
  static let terms = [
    "Без шторки сверху", "Слова рекламы", "Эффект прокрутки", "Сила эффекта",
    "Глубина при прокрутке", "Скрыть трансляции", "Скрыть фото-посты", "Скрывать истории",
    "Формат чисел", "Кнопка «Не интересно»", "Продолжать с места остановки", "Вкладка «Музыка»",
    "Качество видео", "H.264", "Упрощённая лента", "Фильтр по дате", "Ambient",
    "Вибрация в ритм музыки", "Вибрировать на", "Сила вибрации",
  ]
  var fullscreen = false, depth = false, hideLive = false, hidePhotos = false, hideStories = false
  var dislike = false, resume = false, music = true, h264 = false, simple = false, ambient = false,
    beat = false
  var effect = 0, strength = 70, numberStyle = 0, quality = 0, maxAge = 0, mode = 0, power = 1
  struct Words: Codable, Equatable {
    var own = ""
    var useBuiltIn = true
    var valid: Bool { own.utf16.count <= 8000 }
  }
  var words = Words()
  var showsStrength: Bool { effect != 0 }
  mutating func normalize() {
    strength = min(100, max(strength, 10))
    if !Self.hours.contains(maxAge) { maxAge = 0 }
    if !Self.effects.indices.contains(effect) { effect = 0 }
    if !Self.formats.indices.contains(numberStyle) { numberStyle = 0 }
    if !Self.qualities.indices.contains(quality) { quality = 0 }
    if !Self.modes.indices.contains(mode) { mode = 0 }
    if !Self.powers.indices.contains(power) { power = 1 }
  }
  func visibleSlots(adsHidden: Bool) -> [Int] {
    Self.order.indices.filter { index in
      switch Self.order[index] {
      case .ad: !adsHidden
      case .live: !hideLive
      case .photo: !hidePhotos
      case .story: !hideStories
      default: true
      }
    }
  }
  static func interval(_ hours: Int) -> String {
    switch hours {
    case 6, 12: return "\(hours) часов"
    case 24: return "1 день"
    case 48, 72: return "\(hours/24) дня"
    case 120, 168: return "\(hours/24) дней"
    default: return "Выключен"
    }
  }
  static func position(_ hours: Int) -> Double { log1p(Double(hours)) / log1p(168.0) }
}
extension Preferences {
  var currentFeed: FeedOptions {
    get {
      var value = feed ?? FeedOptions()
      if feed == nil {
        value.hideLive = switches.contains("Скрыть трансляции")
        value.hidePhotos = switches.contains("Скрыть фото-посты")
        value.hideStories = switches.contains("Скрывать истории")
        value.resume = switches.contains("Продолжать с места остановки")
      }
      value.normalize()
      return value
    }
    set {
      var v = newValue
      v.normalize()
      feed = v
      switches.subtract([
        "Скрыть трансляции", "Скрыть фото-посты", "Скрывать истории",
        "Продолжать с места остановки", "Вкладка «Музыка»",
      ])
    }
  }
}

extension FeedOptions {
  func formatCount(_ count: Int, locale: Locale) -> String {
    guard count >= 1_000 else { return String(count) }
    if numberStyle == 1 || (numberStyle == 2 && count < 1_000_000) {
      return count.formatted(.number.locale(locale))
        .replacingOccurrences(of: " ", with: "\u{a0}")
        .replacingOccurrences(of: "\u{202f}", with: "\u{a0}")
    }
    return count.formatted(.number.notation(.compactName).precision(.fractionLength(0...1)).locale(locale))
  }
}
