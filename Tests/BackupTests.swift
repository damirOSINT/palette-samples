import Foundation
import Testing

@testable import MargyUI

@Test func previewBackupBeforeApplying() throws {
  var source = Preferences()
  source.selectAccent("Лаванда")
  source.currentFeed.depth = true
  source.icon = "shine"
  source.favorites.insert("JP")
  source.switches.insert("Серии")
  let data = try JSONEncoder().encode(SettingsBackup(source))
  var current = Preferences()
  current.bannerClosed = true
  let result = try SettingsBackup.review(data, current: current)
  #expect(current.icon == "classic")
  #expect(result.changes == ["Оформление", "Значок приложения", "Лента", "Переключатели", "Регион"])
  source.bannerClosed = true
  #expect(result.settings == source)
  let same = try SettingsBackup.review(data, current: result.settings)
  #expect(same.changes.isEmpty)
  #expect(same.settings == result.settings)
}

@Test func rejectInvalidSettings() throws {
  let prefs = Preferences()
  let data = try JSONEncoder().encode(SettingsBackup(prefs))
  var json = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
  for bad in [Data(), Data(repeating: 0, count: SettingsBackup.limit + 1)] {
    #expect(throws: (any Error).self) { try SettingsBackup.review(bad, current: prefs) }
  }
  for (key, invalid) in ["icon": "missing", "country": "x", "accent": "unknown"] {
    var copy = json
    copy[key] = invalid
    let bad = try JSONSerialization.data(withJSONObject: copy)
    #expect(throws: (any Error).self) { try SettingsBackup.review(bad, current: prefs) }
  }
  json["version"] = 2
  let unsupported = try JSONSerialization.data(withJSONObject: json)
  #expect(throws: (any Error).self) { try SettingsBackup.review(unsupported, current: prefs) }
}
