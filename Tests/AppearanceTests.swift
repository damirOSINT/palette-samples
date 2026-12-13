import Foundation
import Testing

@testable import MargyUI

@Test func appearanceMigrationAndModes() throws {
  let old = try JSONDecoder().decode(
    Preferences.self,
    from: Data(
      #"{"accent":"Мята","dark":true,"country":"JP","favorites":[],"switches":[],"icon":"shine","bannerClosed":true}"#
        .utf8))
  #expect(old.look == Appearance())
  var p = old
  p.look.amoled = true
  p.colours[.background] = 0x223344
  p.colours[.selected] = 0xaaff23
  p.look.avatar = .clover
  #expect(Palette(p).background == 0)
  p.dark = false
  #expect(!p.blackCanvas && p.colours[.selected] == nil)
  p.colours = ThemeColours(preset: .vice)
  #expect(Palette(p).viceGradient == [0xe7e4ff, 0xf5e2f8, 0xffdcea])
  #expect(Palette(p).seed == 0xff4fa3)
  p.dark = true
  p.look.amoled = false
  #expect(Palette(p).background == 0x223344 && p.colours[.selected] == 0xaaff23)
  p.colours[.accent] = 0xff12_3456
  #expect(Palette(p).seed == 0x123456)
  p.selectAccent("Лаванда")
  #expect(Palette(p).seed == 0x6750a4 && p.colours[.selected] == 0xaaff23)
  let copy = try JSONDecoder().decode(Preferences.self, from: JSONEncoder().encode(p))
  #expect(copy == p && copy.icon == "shine" && copy.country == "JP")
}

@Test func androidAppearanceValues() {
  #expect(ColourRole.allCases.count == 14)
  #expect(AvatarForm.allCases.count == 10)
  #expect(PressStrength.allCases.map(\.depth) == [0.94, 0.90, 0.84])
  #expect(AvatarForm.cookie.radius(0) == 1)
  for form in AvatarForm.allCases {
    for step in 0..<144 {
      let r = form.radius(Double(step) * .pi / 72)
      #expect((0.67...1.001).contains(r))
    }
  }
  #expect(Menu.results("AMOLED") == ["Оформление"])
}

@Test func accentsStayWithTheirScheme() {
  var p = Preferences(accent: "Лаванда")
  p.selectAccent("Мята")
  #expect(Palette(p).seed == 0x8dd1b0)
  p.dark = false
  #expect(Palette(p).seed == 0x6750a4)
  p.selectAccent("Янтарь")
  #expect(Palette(p).seed == 0xfbc02d)
  p.dark = true
  #expect(Palette(p).seed == 0x8dd1b0)
}

@Test func retiredBarPreferenceDoesNotDiscardOtherSettings() throws {
  var look = Appearance()
  look.avatar = .heart
  look.amoled = true
  let data = try JSONEncoder().encode(look)
  var legacy = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
  legacy["glassBar"] = false
  let saved = try JSONSerialization.data(withJSONObject: legacy)
  let restored = try JSONDecoder().decode(Appearance.self, from: saved)
  #expect(restored == look)
  let updated = try JSONEncoder().encode(restored)
  #expect(!String(decoding: updated, as: UTF8.self).contains("glassBar"))
}
