import Foundation
import Testing

@testable import MargyUI

@Test func savedSettings() throws {
  var p = Preferences()
  p.switches.insert("Призрак")
  p.country = "JP"
  p.favorites.insert("JP")
  let copy = try JSONDecoder().decode(Preferences.self, from: JSONEncoder().encode(p))
  #expect(copy == p)
  #expect(Preferences().switches == ["Быстрый режим", "Спонсор-блок"])
}
@Test func matching() {
  #expect(matches("Япония JP", " jp "))
  #expect(matches("Оформление", "ФОРМ"))
  #expect(!matches("Оформление", "звук"))
}
@Test func menu() {
  #expect(Countries.codes.contains("JP"))
  #expect(Countries.title("") == "Авто")
  #expect(Menu.groups.flatMap { $0 }.count == 11)
  #expect(Menu.results("икон") == ["Значок приложения"])
  #expect(Menu.results("Liquid Glass") == ["Оформление"])
  #expect(Menu.results("спонсор") == ["Спонсор-блок"])
}
