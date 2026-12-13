import Foundation
import Testing

@testable import MargyUI

@Test func androidPaletteParity() {
  // Reference values from the original MaterialSeeds.tone implementation.
  for (name, fill, ink) in [
    ("Розовый", 0xffb0cd, 0x480828), ("Мята", 0x75daac, 0x002b19),
    ("Лаванда", 0xd2bbff, 0x271c49), ("Море", 0xb6c4fe, 0x00234f), ("Роза", 0xfeb2be, 0x4a081e),
  ] {
    let palette = Palette(Preferences(accent: name))
    #expect(palette.primary == fill)
    #expect(palette.onPrimary == ink)
  }
}

@Test func themeSelectionPersists() throws {
  #expect(Set(Palette.seeds.map(\.rgb)).count == 13)
  for seed in Palette.seeds {
    for dark in [true, false] {
      let prefs = Preferences(dark: dark, accent: seed.name)
      let saved = try JSONDecoder().decode(Preferences.self, from: JSONEncoder().encode(prefs))
      let p = Palette(saved)
      #expect(p.seed == seed.rgb)
      #expect(p.primary != p.onPrimary)
      #expect(Palette.ink(p.background) == (dark ? 0xFFFFFF : 0x0A110C))
      #expect(p.harmonic(26, 38, 84) != p.harmonic(-34, 36, 44))
    }
  }
}
