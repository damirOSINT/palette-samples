#if os(iOS)
import SwiftUI
import UniformTypeIdentifiers

private struct SettingsFile: FileDocument {
  static let readableContentTypes: [UTType] = [.json]
  let data: Data
  init(_ settings: Preferences) throws {
    data = try JSONEncoder().encode(SettingsBackup(settings))
  }
  init(configuration: ReadConfiguration) throws {
    guard let contents = configuration.file.regularFileContents,
      contents.count <= SettingsBackup.limit
    else { throw CocoaError(.fileReadCorruptFile) }
    data = contents
  }
  func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
    FileWrapper(regularFileWithContents: data)
  }
}

struct SettingsFiles: View {
  @Environment(Demo.self) private var demo
  @State private var document: SettingsFile?
  @State private var exporting = false
  @State private var importing = false
  @State private var pending: SettingsBackup.Review?
  @State private var confirming = false
  @State private var failed = false

  var body: some View {
    ViewThatFits(in: .horizontal) {
      HStack { actions }
      VStack(alignment: .leading) { actions }
    }
    .font(.footnote.weight(.medium)).foregroundStyle(demo.secondaryInk)
    .fileExporter(isPresented: $exporting, document: document, contentType: .json,
                  defaultFilename: "MargyUI") { result in
      if case .failure(let error) = result { report(error) }
    }
    .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
      do {
        let url = try result.get()
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }
        let data = try file.read(upToCount: SettingsBackup.limit + 1) ?? Data()
        pending = try SettingsBackup.review(data, current: demo.p)
        confirming = true
      } catch { report(error) }
    }
    .alert("Импорт настроек", isPresented: $confirming, presenting: pending) { review in
      if !review.changes.isEmpty {
        Button("Применить") { demo.p = review.settings }
      }
      Button(review.changes.isEmpty ? "Готово" : "Отмена", role: .cancel) {}
    } message: { review in
      Text(review.changes.isEmpty ? "Настройки совпадают" :
        "Будут заменены настройки в разделах «" + review.changes.joined(separator: "», «") + "».")
    }
    .alert("Не удалось обработать файл настроек", isPresented: $failed) {
      Button("Закрыть", role: .cancel) {}
    } message: {
      Text("Проверьте доступ к файлу и формат резервной копии MargyUI для iOS.")
    }
  }

  @ViewBuilder private var actions: some View {
    Button {
      do {
        document = try SettingsFile(demo.p)
        exporting = true
      } catch { report(error) }
    } label: {
      Text("Экспорт настроек").frame(minHeight: 44).padding(.horizontal, 12)
        .contentShape(Rectangle())
    }
    Button { importing = true } label: {
      Text("Импорт настроек").frame(minHeight: 44).padding(.horizontal, 12)
        .contentShape(Rectangle())
    }
  }

  private func report(_ error: Error) {
    if (error as? CocoaError)?.code != .userCancelled { failed = true }
  }
}
#endif
