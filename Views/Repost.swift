#if os(iOS)
import CoreText
import SwiftUI
import UIKit

// Snapshot of the public MargyT settings for this repost.
struct RepostAuthor {
  enum Mark { case owner, tilcayo }
  let name: String
  let avatar: String
  let nicknameFont: String?
  let marks: [Mark]

  static let narezany = RepostAuthor(
    name: "narezany", avatar: "narezany",
    nicknameFont: "lilita", marks: [.owner, .tilcayo])
}

struct Repost: View {
  let author: RepostAuthor
  @Environment(\.dynamicTypeSize) private var textSize

  private static let lilita: Font = {
    guard let url = Bundle.module.url(forResource: "nick_lilita", withExtension: "ttf") else {
      assertionFailure("Missing Lilita")
      return .subheadline.bold()
    }
    CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    guard UIFont(name: "LilitaOneRus", size: 14) != nil else {
      assertionFailure("Cannot load Lilita")
      return .subheadline.bold()
    }
    return .custom("LilitaOneRus", size: 14, relativeTo: .caption)
  }()

  @ViewBuilder private var avatar: some View {
    if let path = Bundle.module.path(forResource: author.avatar, ofType: "jpg"),
      let image = UIImage(contentsOfFile: path)
    {
      ProfilePicture(image: Image(uiImage: image), side: 28).accessibilityHidden(true)
    }
  }
  private var badges: some View {
    ForEach(author.marks, id: \.self) { mark in
      switch mark {
      case .owner:
        // Visible bounds of the crown and note in the source PNG, as in Badge.crop.
        Image(resource: "owner").renderingMode(.template).resizable()
          .frame(width: 17.8, height: 17.8).offset(x: 0.23, y: 1.25)
          .frame(width: 9, height: 14).clipped()
          .foregroundStyle(Color(rgb: 0x8DD1B0)).accessibilityLabel("Владелец MargyT")
      case .tilcayo:
        Image(resource: "present").resizable().scaledToFit().padding(1.4)
          .frame(width: 14, height: 14)
          .background(
            RadialGradient(
              colors: [Color(rgb: 0x8DD1B0), Color(rgb: 0x3E8F6E)],
              center: UnitPoint(x: 0.5, y: 0.4), startRadius: 0, endRadius: 10.5),
            in: RoundedRectangle(cornerRadius: 3.92)
          )
          .accessibilityLabel("Подарок Tilcayo")
      }
    }
  }
  private var name: some View {
    Text(author.name)
      .font(author.nicknameFont == "lilita" ? Self.lilita : .subheadline.bold())
  }
  var body: some View {
    if textSize.isAccessibilitySize {
      VStack(alignment: .leading, spacing: 5) {
        HStack(spacing: 5) {
          avatar
          badges
        }
        name
        Text("репостнул").font(.caption.weight(.semibold))
      }.fixedSize(horizontal: false, vertical: true)
    } else {
      HStack(spacing: 4) {
        avatar
        HStack(spacing: 3) {
          name
          badges
          Text("репостнул").font(.caption.weight(.semibold))
        }
        .lineLimit(1).minimumScaleFactor(0.78)
        .foregroundStyle(.black).padding(.horizontal, 10).frame(minHeight: 29)
        .background(.white.opacity(0.85), in: Capsule())
        Image(resource: "feed_repost").resizable().scaledToFit().frame(width: 16, height: 16)
          .frame(width: 32, height: 28).background(.white.opacity(0.13), in: Capsule())
          .overlay(Capsule().stroke(.white.opacity(0.24), lineWidth: 0.7))
          .accessibilityLabel("Репост")
      }
    }
  }
}
#endif
