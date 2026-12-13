import Foundation

// Names and order follow MargyT's AvatarShape.ALL and UiMotion.
enum AvatarForm: String, CaseIterable, Codable {
  case circle = "Круг"
  case rounded = "Скруглённый"
  case square = "Квадрат"
  case cookie = "Печенье"
  case clover = "Клевер"
  case burst = "Вспышка"
  case sun = "Солнце"
  case pentagon = "Пятиугольник"
  case hexagon = "Шестиугольник"
  case heart = "Сердце"

  func radius(_ a: Double) -> Double {
    switch self {
    case .cookie: return 0.92 + 0.08 * cos(9 * a)
    case .clover: return 0.84 + 0.16 * cos(4 * a + .pi)
    case .burst: return 0.90 + 0.10 * cos(12 * a)
    case .sun: return 0.87 + 0.13 * cos(8 * a)
    case .pentagon, .hexagon:
      let slice = 2 * Double.pi / (self == .pentagon ? 5 : 6)
      let flat = cos(slice / 2) / cos(a.truncatingRemainder(dividingBy: slice) - slice / 2)
      return -log(exp(-36 * flat) + exp(-36 * 0.93)) / (36 * 0.93)
    default: return 1
    }
  }
}

enum PressStrength: String, CaseIterable, Codable {
  case soft = "Мягко"
  case normal = "Обычно"
  case strong = "Сильно"
  var depth: Double {
    switch self {
    case .soft: 0.94
    case .normal: 0.90
    case .strong: 0.84
    }
  }
}

enum ContentFace: String, CaseIterable, Codable {
  case system = "Системный"
  case nunito = "Nunito"
  case light = "Тонкий"
  case narrow = "Узкий"
  case serif = "С засечками"
  case mono = "Моноширинный"
}

enum ThemePreset: String, CaseIterable, Codable {
  case classic = "Классический"
  case blue = "Синий"
  case vice = "Вайс-Сити"
  var accent: Int {
    switch self {
    case .classic: 0xfe2c55
    case .blue: 0x3d8bff
    case .vice: 0xff4fa3
    }
  }
  func background(dark: Bool) -> Int {
    switch self {
    case .classic: dark ? 0x161823 : 0xf8f8f8
    case .blue: dark ? 0x0d1b2a : 0xeaf3fa
    case .vice: dark ? 0x1b1030 : 0xfce8f3
    }
  }
  func text(dark: Bool) -> Int { dark ? 0xffffff : self == .vice ? 0x2a1240 : 0x161823 }
}

enum ColourRole: String, CaseIterable {
  case accent = "Цвет акцента"
  case background = "Основной фон"
  case secondaryBackground = "Дополнительный фон"
  case surface = "Панели и карточки"
  case text = "Основной текст"
  case secondaryText = "Вторичный текст"
  case divider = "Разделители"
  case selected = "Выбранная вкладка"
  case nav = "Значки навигации"
  case control = "Активные элементы"
  case switches = "Включённые переключатели"
  case progress = "Ползунки и прогресс"
  case profile = "Акцент профиля"
  case nickname = "Цвет ника"
}

struct ThemeColours: Codable, Equatable {
  var preset: ThemePreset?
  init(preset: ThemePreset? = nil) { self.preset = preset }
  private var changes = [String: Int]()
  subscript(_ role: ColourRole) -> Int? {
    get { changes[role.rawValue] }
    set { changes[role.rawValue] = newValue.map { $0 & 0xFFFFFF } }
  }
  var edited: Bool { !changes.isEmpty }
}

struct Appearance: Codable, Equatable {
  var dark = ThemeColours(), light = ThemeColours()
  var amoled = false, spin = false
  var avatar = AvatarForm.circle
  var font = ContentFace.system
  var spring = true, bounce = true
  private var listMotion: Bool?
  var animateLists: Bool {
    get { listMotion ?? true }
    set { listMotion = newValue ? nil : false }
  }
  var strength = PressStrength.normal
}

extension Preferences {
  var look: Appearance {
    get { appearance ?? Appearance() }
    set { appearance = newValue }
  }
  var colours: ThemeColours {
    get { dark ? look.dark : look.light }
    set { if dark { look.dark = newValue } else { look.light = newValue } }
  }
  var blackCanvas: Bool { dark && look.amoled }
  mutating func selectAccent(_ name: String) {
    guard let seed = Palette.seeds.first(where: { $0.name == name }) else { return }
    colours.preset = nil
    colours[.accent] = seed.rgb
  }
}

extension ThemeColours {
  var valid: Bool {
    changes.allSatisfy { ColourRole(rawValue: $0.key) != nil && (0...0xFFFFFF).contains($0.value) }
  }
}
