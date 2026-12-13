#if os(iOS)
import CoreText
import SwiftUI
import UIKit

extension Demo {
  func colour(_ role: ColourRole, _ fallback: Color) -> Color {
    guard let rgb = p.colours[role] else { return fallback }
    return Color(rgb: rgb)
  }
  var ink: Color { Color(rgb: palette.text) }
  var secondaryInk: Color { colour(.secondaryText, ink.opacity(0.65)) }
  var control: Color { colour(.control, tint) }
  var controlInk: Color {
    if let rgb = p.colours[.control] { return Color(rgb: Palette.ink(rgb)) }
    return Color(rgb: palette.onPrimary)
  }
  var canvasFallback: Color { Color(rgb: palette.background) }
  var canvas: AnyShapeStyle {
    guard let rgb = palette.viceGradient else {
      return AnyShapeStyle(Color(rgb: palette.background))
    }
    return AnyShapeStyle(
      LinearGradient(
        stops: [
          .init(color: Color(rgb: rgb[0]), location: 0),
          .init(color: Color(rgb: rgb[1]), location: 0.55),
          .init(color: Color(rgb: rgb[2]), location: 1),
        ], startPoint: .topLeading, endPoint: .bottomTrailing))
  }
}

extension ContentFace {
  private static let nunitoName: String? = {
    guard let url = Bundle.module.url(forResource: "nunito", withExtension: "ttf") else { return nil }
    CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    return UIFont(name: "Nunito-ExtraLight", size: 15)?.fontName
  }()
  func face(_ style: Font.TextStyle) -> Font {
    switch self {
    case .system: return .system(style)
    case .nunito:
      guard let name = Self.nunitoName else { return .system(style, design: .rounded) }
      return .custom(name, size: style == .headline ? 17 : 15, relativeTo: style)
        .weight(style == .headline ? .bold : .medium)
    case .light: return .system(style, weight: .light)
    case .narrow: return .system(style).width(.condensed)
    case .serif: return .system(style, design: .serif)
    case .mono: return .system(style, design: .monospaced)
    }
  }
}

// Port of AvatarShape.unit, in the same [-1,1] coordinate space.
struct AvatarOutline: Shape {
  let form: AvatarForm
  var angle: Double = 0

  func path(in rect: CGRect) -> Path {
    var p = Path()
    let unit = CGRect(x: -1, y: -1, width: 2, height: 2)
    switch form {
    case .circle: p.addEllipse(in: unit)
    case .rounded: p.addRoundedRect(in: unit, cornerSize: CGSize(width: 0.44, height: 0.44))
    case .square: p.addRect(unit)
    case .heart:
      p.addArc(
        center: CGPoint(x: -0.45, y: -0.45), radius: 0.55, startAngle: .degrees(-35.1),
        endAngle: .degrees(-210), clockwise: true)
      p.addCurve(
        to: CGPoint(x: 0, y: 1), control1: CGPoint(x: -0.7, y: 0.25),
        control2: CGPoint(x: -0.28, y: 0.7))
      p.addCurve(
        to: CGPoint(x: 0.926, y: -0.175), control1: CGPoint(x: 0.28, y: 0.7),
        control2: CGPoint(x: 0.7, y: 0.25))
      p.addArc(
        center: CGPoint(x: 0.45, y: -0.45), radius: 0.55, startAngle: .degrees(30),
        endAngle: .degrees(-144.9), clockwise: true)
      p.closeSubpath()
    default:
      for i in 0..<144 {
        let a = Double(i) * .pi / 72
        let r = form.radius(a)
        let point = CGPoint(x: r * sin(a), y: -r * cos(a))
        if i == 0 { p.move(to: point) } else { p.addLine(to: point) }
      }
      p.closeSubpath()
    }
    if angle != 0 { p = p.applying(CGAffineTransform(rotationAngle: angle)) }
    let b = p.boundingRect
    let scale = min(rect.width, rect.height) / max(2, b.width, b.height)
    return p.applying(
      CGAffineTransform(translationX: rect.midX, y: rect.midY)
        .scaledBy(x: scale, y: scale).translatedBy(x: -b.midX, y: -b.midY))
  }
}

struct ProfilePicture: View {
  @Environment(Demo.self) private var demo
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.scenePhase) private var phase
  let image: Image
  let side: CGFloat
  var border = false
  var body: some View {
    let look = demo.p.look
    if look.spin && look.avatar != .circle && !reduceMotion && phase == .active {
      TimelineView(.animation(minimumInterval: 1.0 / 30)) { tick in
        let t = tick.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 9)
        picture(AvatarOutline(form: look.avatar, angle: t * 2 * .pi / 9))
      }
    } else {
      picture(AvatarOutline(form: look.avatar))
    }
  }
  private func picture(_ shape: AvatarOutline) -> some View {
    image.resizable().scaledToFill().frame(width: side, height: side)
      .clipShape(shape).overlay {
        if border { shape.stroke(demo.colour(.profile, .white), lineWidth: 1.5) }
      }
  }
}

struct FeedPress: ButtonStyle {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  let look: Appearance
  func makeBody(configuration: Configuration) -> some View {
    let active = look.spring && !reduceMotion
    configuration.label.scaleEffect(active && configuration.isPressed ? look.strength.depth : 1)
      .animation(
        active ? .spring(duration: 0.3, bounce: 0.32) : nil, value: configuration.isPressed)
  }
}
#endif
