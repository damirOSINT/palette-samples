import Foundation

// MargyT 8eb71f5: MaterialSeeds.tone, Design.m3Primary and SettingsActivity.md3Harmonic.
// Retain the former iOS pink preset alongside the 12 explicit Android seeds.
struct Palette {
  static let seeds: [(name: String, rgb: Int)] = [
    ("Розовый", 0xFF50A1), ("Мята", 0x8DD1B0), ("Лаванда", 0x6750A4),
    ("Море", 0x4285F4), ("Бирюза", 0x00897B), ("Зелёный", 0x43A047),
    ("Янтарь", 0xFBC02D), ("Оранжевый", 0xFB8C00), ("Красный", 0xE53935),
    ("Роза", 0xD81B60), ("Фиолетовый", 0x8E24AA), ("Кофе", 0x6D4C41),
    ("Сине-серый", 0x546E7A),
  ]
  let seed: Int
  let dark: Bool
  private let hue: Double
  let roles: ThemeColours
  let black: Bool

  init(_ p: Preferences) {
    dark = p.dark
    let fallback = Self.seeds.first { $0.name == p.accent }?.rgb ?? Self.seeds[0].rgb
    roles = p.colours
    black = p.blackCanvas
    let color = roles[.accent] ?? roles.preset?.accent ?? fallback
    seed = color
    func linear(_ component: Int) -> Double {
      let v = Double(component & 255) / 255
      return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
    }
    func f(_ t: Double) -> Double {
      t > 216 / 24389.0 ? cbrt(t) : (24389 / 27.0 * t + 16) / 116
    }
    let r = linear(color >> 16)
    let g = linear(color >> 8)
    let b = linear(color)
    let x = f((r * 0.4124 + g * 0.3576 + b * 0.1805) / 0.95047)
    let y = f(r * 0.2126 + g * 0.7152 + b * 0.0722)
    let z = f((r * 0.0193 + g * 0.1192 + b * 0.9505) / 1.08883)
    hue = atan2(200 * (y - z), 500 * (x - y))
  }

  func tone(_ chroma: Double, _ rotation: Double, _ lightness: Double) -> Int {
    func inverse(_ t: Double) -> Double {
      let cube = t * t * t
      return cube > 216 / 24389.0 ? cube : (116 * t - 16) / (24389 / 27.0)
    }
    func channel(_ component: Double) -> Int {
      let v = max(0, min(1, component))
      let encoded = v <= 0.0031308 ? 12.92 * v : 1.055 * pow(v, 1 / 2.4) - 0.055
      return Int((255 * encoded).rounded())
    }
    let angle = hue + rotation * .pi / 180
    let ca = cos(angle)
    let sa = sin(angle)
    let fy = (lightness + 16) / 116
    let y = inverse(fy)
    var c = chroma
    while true {
      let x = 0.95047 * inverse(fy + c * ca / 500)
      let z = 1.08883 * inverse(fy - c * sa / 200)
      let r = x * 3.2406 - y * 1.5372 - z * 0.4986
      let g = -x * 0.9689 + y * 1.8758 + z * 0.0415
      let b = x * 0.0557 - y * 0.2040 + z * 1.0570
      if c == 0 || (min(r, g, b) >= -0.002 && max(r, g, b) <= 1.002) {
        return channel(r) << 16 | channel(g) << 8 | channel(b)
      }
      c = max(0, c - 1)
    }
  }

  func harmonic(_ rotation: Double, _ chroma: Double, _ level: Double) -> Int {
    let light = level < 38 ? level + 8 : (level < 60 ? level + 6 : min(92, level + 5))
    return tone(dark ? chroma : chroma * 0.85, rotation, dark ? level : light)
  }

  var primary: Int { dark ? tone(42, 0, 80) : tone(46, 0, 38) }
  var onPrimary: Int { dark ? tone(32, 0, 14) : 0xFFFFFF }
  var background: Int {
    black
      ? 0 : roles[.background] ?? roles.preset?.background(dark: dark) ?? tone(5, 0, dark ? 5 : 97)
  }
  var viceGradient: [Int]? {
    guard !black, roles.preset == .vice, roles[.background] == nil else { return nil }
    return dark ? [0x1a1450, 0x2c1350, 0x481444] : [0xe7e4ff, 0xf5e2f8, 0xffdcea]
  }
  var text: Int { roles[.text] ?? roles.preset?.text(dark: dark) ?? (dark ? 0xffffff : 0x161823) }
  var surface: Int { roles[.surface] ?? tone(8, 0, dark ? 15 : 91) }
  var hero: Int { dark ? harmonic(0, 44, 68) : harmonic(0, 46, 56) }
  var pill: Int { tone(21, 0, 13) }

  static func ink(_ rgb: Int) -> Int {
    let r = Double(rgb >> 16)
    let g = Double((rgb >> 8) & 255)
    let b = Double(rgb & 255)
    return 0.299 * r + 0.587 * g + 0.114 * b > 127.5 ? 0x0A110C : 0xFFFFFF
  }
}
