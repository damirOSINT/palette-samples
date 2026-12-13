#if os(iOS)
import SwiftUI

struct FeedSettings: View {
  @Environment(Demo.self) private var demo
  @Binding var settings: FeedOptions
  @State private var editWords = false

  private func choice(_ label: String, _ items: [String], _ value: Binding<Int>) -> some View {
    Picker(label, selection: value) {
      ForEach(items.indices, id: \.self) { i in Text(items[i]).tag(i) }
    }.pickerStyle(.navigationLink)
  }

  var body: some View {
    Section {
      Text("Эфиры, фото, истории, упрощённая лента и фильтр по дате").foregroundStyle(.secondary)
    }
    Section("Лента") {
      Toggle("Без шторки сверху", isOn: $settings.fullscreen)
      FeedStrip(settings: settings, adsHidden: false)
      Button {
        editWords = true
      } label: {
        VStack(alignment: .leading, spacing: 4) {
          Text("Слова рекламы")
          Text("Свои слова и встроенный список").font(.footnote).foregroundStyle(.secondary)
        }
      }.sheet(isPresented: $editWords) {
        WordsEditor(initial: settings.words) { settings.words = $0 }
      }
      choice("Эффект прокрутки", FeedOptions.effects, $settings.effect)
      if settings.showsStrength {
        VStack(alignment: .leading) {
          LabeledContent("Сила эффекта", value: "\(settings.strength)%")
          Slider(
            value: Binding(
              get: { Double(settings.strength) }, set: { settings.strength = Int($0.rounded()) }),
            in: 10...100, step: 1
          )
          .tint(demo.colour(.progress, demo.tint)).accessibilityLabel("Сила эффекта")
          .accessibilityValue("\(settings.strength)%")
        }
      }
      Toggle("Глубина при прокрутке", isOn: $settings.depth)
      Toggle("Скрыть трансляции", isOn: $settings.hideLive)
      Toggle("Скрыть фото-посты", isOn: $settings.hidePhotos)
      Toggle("Скрывать истории", isOn: $settings.hideStories)
      choice("Формат чисел", FeedOptions.formats, $settings.numberStyle)
      Toggle("Кнопка «Не интересно»", isOn: $settings.dislike)
      Toggle("Продолжать с места остановки", isOn: $settings.resume)
      Toggle("Вкладка «Музыка»", isOn: $settings.music)
    }
    Section("Качество видео") {
      choice("Качество видео", FeedOptions.qualities, $settings.quality)
      Toggle("H.264 для слабых телефонов", isOn: $settings.h264)
    }
    Section {
      Toggle("Упрощённая лента", isOn: $settings.simple)
    } header: {
      Text("Упрощённая лента")
    } footer: {
      Text(
        "Меньше всего поверх видео: без вкладок сверху, аватара и пластинки. Идея из мода TikTok You."
      )
    }
    Section {
      FeedAges(hours: settings.maxAge)
      Picker("Фильтр по дате", selection: $settings.maxAge) {
        ForEach(FeedOptions.hours, id: \.self) { h in Text(FeedOptions.interval(h)).tag(h) }
      }
    } header: {
      Text("Фильтр по дате")
    } footer: {
      Text("Видео старше выбранного не показываются. Свои видео и эфиры остаются.")
    }
    Section {
      Toggle("Режим Ambient", isOn: $settings.ambient)
    } header: {
      Text("Ambient")
    } footer: {
      Text("Полосы вокруг видео светятся его же цветами, как в YouTube.")
    }
    Section("Вибрация в ритм музыки") {
      Toggle("Вибрация в ритм музыки", isOn: $settings.beat)
      if settings.beat {
        choice("Вибрировать на", FeedOptions.modes, $settings.mode)
        choice("Сила вибрации", FeedOptions.powers, $settings.power)
      }
    }
  }
}

private struct WordsEditor: View {
  @Environment(Demo.self) private var demo
  @State private var draft: FeedOptions.Words
  @Environment(\.dismiss) var dismiss
  let save: (FeedOptions.Words) -> Void
  init(initial: FeedOptions.Words, save: @escaping (FeedOptions.Words) -> Void) {
    _draft = State(initialValue: initial)
    self.save = save
  }
  var body: some View {
    NavigationStack {
      Form {
        Section {
          TextEditor(text: $draft.own).frame(minHeight: 132).autocorrectionDisabled()
            .accessibilityLabel("Свои слова")
        } footer: {
          Text(
            draft.valid
              ? "По одному слову или фразе в строке."
              : "Список слишком длинный. Сократите его перед сохранением.")
        }
        Toggle("Встроенный список (\(FeedWords.builtIn.count))", isOn: $draft.useBuiltIn)
        DisclosureGroup("Встроенные") {
          Text(FeedWords.builtIn.joined(separator: ", ")).font(.footnote)
        }
      }.scrollContentBackground(.hidden).background(demo.canvas, ignoresSafeAreaEdges: .all)
        .navigationTitle(
          "Слова рекламы"
        ).navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
          ToolbarItem(placement: .confirmationAction) {
            Button("Сохранить") {
              save(draft)
              dismiss()
            }.disabled(!draft.valid)
          }
        }
    }
  }
}

// SettingsPictures.Feed, lines 258–333. The ad state is supplied separately from the sponsor settings.
private struct FeedStrip: View {
  let settings: FeedOptions
  let adsHidden: Bool
  @Environment(\.accessibilityReduceMotion) var reduceMotion
  var body: some View {
    let slots = settings.visibleSlots(adsHidden: adsHidden)
    let count = FeedOptions.order.count - slots.count
    let caption = count == 0 ? "Лента как у TikTok" : "Скрыто: \(count)"
    VStack(spacing: 10) {
      GeometryReader { geo in
        let scale = min(1, geo.size.width / 346)
        HStack(spacing: 6 * scale) {
          ForEach(slots, id: \.self) { i in
            let kind = FeedOptions.order[i]
            let tone = Color(rgb: kind.rgb)
            RoundedRectangle(cornerRadius: 9 * scale)
              .fill(tone)
              .overlay {
                RoundedRectangle(cornerRadius: 9 * scale).fill(
                  LinearGradient(
                    colors: [.white.opacity(0.15), .black.opacity(0.35)], startPoint: .top,
                    endPoint: .bottom))
              }
              .frame(width: 38 * scale, height: 92 * scale)
              .overlay {
                if kind == .video {
                  Image(systemName: "play.fill").font(.system(size: 14 * scale)).foregroundStyle(
                    .white.opacity(0.85))
                } else {
                  Text(kind.label).font(.system(size: 10 * scale, weight: .bold)).foregroundStyle(
                    .white
                  ).fixedSize().rotationEffect(.degrees(-90))
                }
              }
              .transition(.scale(scale: 0.01, anchor: .center).combined(with: .opacity))
          }
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
          .animation(reduceMotion ? nil : .easeInOut(duration: 0.38), value: slots)
      }.frame(height: 92)
      Text(caption).font(.caption).foregroundStyle(.secondary)
    }.padding(.vertical, 8).accessibilityElement(children: .ignore).accessibilityLabel(caption)
  }
}

// SettingsPictures.Ages, lines 767–830.
private struct FeedAges: View {
  let hours: Int
  @Environment(Demo.self) var demo
  @Environment(\.accessibilityReduceMotion) var reduceMotion
  var body: some View {
    let cut = hours == 0 ? 168 : hours
    let accent = demo.tint
    GeometryReader { proxy in
      let width = max(0, proxy.size.width - 56)
      let edge = CGFloat(FeedOptions.position(cut)) * width
      ZStack(alignment: .topLeading) {
        Capsule().fill(.secondary.opacity(0.14)).frame(width: width, height: 4).offset(x: 28, y: 52)
        Capsule().fill(accent.opacity(0.35)).frame(width: edge, height: 4).offset(x: 28, y: 52)
        ForEach(FeedOptions.agePoints, id: \.self) { age in
          RoundedRectangle(cornerRadius: 3).fill(
            age <= cut ? accent : Color.secondary.opacity(0.25)
          )
          .frame(width: 14, height: 18).overlay {
            if age > cut { Image(systemName: "xmark").font(.caption2).foregroundStyle(.red) }
          }.position(x: 28 + width * CGFloat(FeedOptions.position(age)), y: 37)
        }
        if cut < 168 {
          Capsule().fill(accent).frame(width: 3, height: 44).position(x: 28 + edge, y: 42)
        }
        Text("сейчас").position(x: 28, y: 80)
        Text("день").position(x: 28 + width * CGFloat(FeedOptions.position(24)), y: 80)
        Text("неделя").position(x: 28 + width, y: 80)
      }.font(.caption2).animation(reduceMotion ? nil : .easeInOut(duration: 0.42), value: cut)
    }.frame(height: 100).accessibilityHidden(true)
  }
}
#endif
