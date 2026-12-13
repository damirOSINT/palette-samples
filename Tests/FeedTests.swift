import Foundation
import Testing

@testable import MargyUI

@Test func stripCombinations() {
  for mask in 0..<16 {
    var f = FeedOptions()
    f.hideLive = mask & 1 != 0
    f.hidePhotos = mask & 2 != 0
    f.hideStories = mask & 4 != 0
    let slots = f.visibleSlots(adsHidden: mask & 8 != 0)
    #expect(slots.count == 8 - mask.nonzeroBitCount)
    #expect(slots.filter { FeedOptions.order[$0] == .video } == [0, 3, 7])
    #expect(slots.contains(6))
    for (bit, slot) in [2, 4, 5, 1].enumerated() {
      #expect(slots.contains(slot) == (mask & (1 << bit) == 0))
    }
  }
}
@Test func legacyPreferences() throws {
  var old = Preferences()
  old.country = "JP"
  old.switches.formUnion([
    "Скрыть трансляции", "Скрыть фото-посты", "Скрывать истории", "Продолжать с места остановки",
    "Вкладка «Музыка»",
  ])
  let data = try JSONEncoder().encode(old)
  var v = try JSONDecoder().decode(Preferences.self, from: data)
  #expect(v.currentFeed.hideLive && v.currentFeed.hidePhotos && v.currentFeed.hideStories)
  #expect(v.currentFeed.resume && v.currentFeed.music)
  v.currentFeed.hidePhotos = false
  v.currentFeed.maxAge = 72
  let saved = try JSONDecoder().decode(Preferences.self, from: JSONEncoder().encode(v))
  #expect(
    saved.currentFeed.hideLive && !saved.currentFeed.hidePhotos && saved.currentFeed.hideStories)
  #expect(saved.country == "JP" && saved.currentFeed.maxAge == 72)
  #expect(saved.switches == Preferences().switches)
}
@Test func feedValues() throws {
  var f = FeedOptions()
  for (index, _) in FeedOptions.effects.enumerated() {
    f.effect = index
    #expect(f.showsStrength == (index != 0))
  }
  #expect(f.strength == 70)
  f.strength = -1
  f.normalize()
  #expect(f.strength == 10)
  f.strength = 120
  f.effect = 200
  f.maxAge = 999
  f.normalize()
  #expect(f.strength == 100 && f.effect == 0 && f.maxAge == 0)
  #expect(
    FeedOptions.hours.map(FeedOptions.interval) == [
      "Выключен", "6 часов", "12 часов", "1 день", "2 дня", "3 дня", "5 дней", "7 дней",
    ])
  for h in FeedOptions.hours {
    f.maxAge = h
    let clone = try JSONDecoder().decode(FeedOptions.self, from: JSONEncoder().encode(f))
    #expect(clone.maxAge == h)
  }
  #expect(FeedOptions.position(168) == 1 && FeedOptions.position(0) == 0)
  #expect(FeedWords.builtIn.count == 192)
  #expect(Menu.results("Фильтр по дате") == ["Лента"])
}
@Test func wordsBoundary() {
  var w = FeedOptions.Words()
  w.own = String(repeating: "я", count: 8000)
  #expect(w.valid)
  w.own.append("я")
  #expect(!w.valid)
}

@Test func musicDefaultsAndOptOut() throws {
  var p = Preferences()
  #expect(p.currentFeed.music)
  p.currentFeed.music = false
  let saved = try JSONDecoder().decode(Preferences.self, from: JSONEncoder().encode(p))
  #expect(!saved.currentFeed.music)
}

@Test func feedNavigationVariants() {
  let ref = FeedNavigation.reference
  #expect(ref.visibleItems(music: true) == [.home, .music, .create, .inbox, .profile])
  #expect(ref.visibleItems(music: false)[1] == .discover)
  let variant = FeedNavigation(
    tabs: [.following, .forYou, .following], items: [.home, .friends, .create, .profile])
  #expect(variant.tabs == [.following, .forYou])
  #expect(variant.active(.community) == .forYou)
  #expect(variant.visibleItems(music: false)[1] == .friends)
  #expect(variant.visibleItems(music: true)[1] == .music)
  let minimal = FeedNavigation(tabs: [], items: [.home, .create])
  #expect(minimal.active(.community) == nil)
  #expect(minimal.visibleItems(music: true) == [.home, .create])
}
