#if os(iOS)
import SwiftUI

struct Details: View {
  let link: SectionLink
  @Environment(Demo.self) var demo
  @Environment(\.dismiss) var dismiss
  @State private var reset = false
  @State private var search = ""
  var body: some View {
    NavigationStack {
      Group {
        if link.title == "Значок приложения" {
          IconChoices()
        } else {
          Form {
            switch link.title {
            case "Оформление":
              AppearanceSettings().foregroundStyle(demo.ink)
            case "Регион":
              Section {
                TextField("Поиск страны", text: $search)
                Button {
                  demo.p.country = ""
                } label: {
                  HStack {
                    Text("Авто")
                    Spacer()
                    if demo.p.country.isEmpty { Image(systemName: "checkmark") }
                  }
                }
              }
              let codes = Countries.codes.filter { matches(Countries.title($0) + " " + $0, search) }
              if codes.isEmpty { ContentUnavailableView.search(text: search) }
              ForEach([true, false], id: \.self) { favorite in
                let items = codes.filter { demo.p.favorites.contains($0) == favorite }
                if !items.isEmpty {
                  Section(favorite ? "Избранное" : "Страны") {
                    ForEach(items, id: \.self) { code in
                      HStack {
                        Button {
                          demo.p.country = code
                        } label: {
                          HStack {
                            Text(Countries.title(code)).foregroundStyle(.primary)
                            Spacer()
                            if demo.p.country == code { Image(systemName: "checkmark") }
                          }.contentShape(Rectangle())
                        }.accessibilityIdentifier("country." + code)
                        Button {
                          if favorite {
                            demo.p.favorites.remove(code)
                          } else {
                            demo.p.favorites.insert(code)
                          }
                        } label: {
                          Image(systemName: favorite ? "star.fill" : "star").frame(
                            width: 44, height: 44)
                        }
                        .accessibilityLabel(favorite ? "Убрать из избранного" : "В избранное")
                      }.buttonStyle(.borderless)
                    }
                  }
                }
              }
            case "О проекте":
              Text(
                "MargyT 2.5.2 · re³MargyT"
              )
              authors
              Button("Сбросить настройки", role: .destructive) { reset = true }
            case "Поддержать", "Благодарности":
              authors
            case "Марги-коины": Text("0 монет")
            case "Почта": Text("Нет новых сообщений")
            case "Профиль":
              Text("Brutal")
            case "Плагины": Text("Нет установленных плагинов")
            default:
              Section {
                ForEach(Menu.samples[link.title] ?? [], id: \.self) { item in
                  Toggle(item, isOn: demo.flag(item))
                }
              }
            }
          }
          .scrollContentBackground(.hidden).background(demo.canvas, ignoresSafeAreaEdges: .all)
        }
      }
      .navigationTitle(link.title).navigationBarTitleDisplayMode(.inline)
      .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Готово") { dismiss() } } }
      .alert("Сбросить настройки?", isPresented: $reset) {
        Button("Сбросить", role: .destructive) {
          demo.p = Preferences()
          dismiss()
        }
        Button("Отмена", role: .cancel) {}
      }
    }
  }
  private var authors: some View {
    Section("MargyT · @narezany") {
      Text("Модификация для iOS на основе MargyT. Не выпущена автором оригинала.")
      Link("Проект MargyT", destination: URL(string: "https://git.narez.xyz/narezany/MargyT")!)
      Link("Boosty", destination: URL(string: "https://boosty.to/ega_link")!)
      Link("FunPay", destination: URL(string: "https://funpay.com/lots/offer?id=80127335")!)
      Link("Автор", destination: URL(string: "https://t.me/narezany")!)
      Link(
        "Поддержать · ЮMoney", destination: URL(string: "https://yoomoney.ru/to/4100118196133693")!)
    }
  }
}
#endif
