// TaraCharacter.swift
// رسمة تارا (النجمة الصفراء) بكل تعابير وجهها، مرسومة بالكود بـ Canvas
// عشان تتكبّر وتتصغّر بأي حجم بدون ما تخرب.

import SwiftUI

/// تعابير وجه تارا. رسمناها في التصميم ونقلنا أشكالها هنا كما هي.
enum TaraFace {
    /// عيون مفتوحة وابتسامة كبيرة (الرئيسية، البحث، المفضلة الفاضية)
    case happy
    /// عيون مسكّرة (المكتبة الفاضية، بدون اتصال)
    case sleepy
    /// فم مفتوح من الفرحة (كفو عليك)
    case excited
    /// مصدومة: عيون كبيرة مدوّرة وفم «O» (ما لقينا أنشطة)
    case surprised
    /// وجه الشعار في شاشة البداية (العيون أقرب لبعض)
    case logo
    /// غمزة الشعار في شاشة البداية
    case logoWink
    /// نجمة بدون وجه (النجمة الصغيرة في الشعار)
    case plain
}

/// تارا: نجمة صفراء بتدرّج وظل وخدود، والوجه حسب `face`.
/// تُرسم بـ Canvas بنفس إحداثيات تصميمنا (٣٧٢ × ٣٧٢)، فتتكبّر وتتصغّر بدون ما تخرب.
struct TaraView: View {
    /// تعبير الوجه
    var face: TaraFace = .happy
    /// وين تطالع: -١ يسار، ٠ قدّام، ١ يمين (تتحرك العيون بس)
    var look: CGFloat = 0

    // أشكال الرسمة (من تصميمنا)، `static` عشان تنحسب مرة وحدة بس
    /// شكل النجمة
    private static let star = Path(svg: "M239.9 94.6 Q256.0 65.0 272.1 94.6 L302.1 149.6 Q313.6 170.7 337.3 175.1 L398.8 186.6 Q431.9 192.8 408.8 217.3 L365.8 262.8 Q349.2 280.3 352.3 304.2 L360.4 366.2 Q364.7 399.7 334.3 385.2 L277.7 358.3 Q256.0 348.0 234.3 358.3 L177.7 385.2 Q147.3 399.7 151.6 366.2 L159.7 304.2 Q162.8 280.3 146.2 262.8 L103.2 217.3 Q80.1 192.8 113.2 186.6 L174.7 175.1 Q198.4 170.7 209.9 149.6 Z")
    private static let shine = Path(svg: "M228 176 Q236 140 258 122")
    private static let closedLeftEye = Path(svg: "M196 266 Q212 280 228 266")
    private static let closedRightEye = Path(svg: "M284 266 Q300 280 316 266")
    private static let bigSmile = Path(svg: "M226 296 Q256 330 286 296")
    private static let smallSmile = Path(svg: "M240 302 Q256 316 272 302")
    private static let openMouth = Path(svg: "M222 298 Q256 350 290 298 Z")
    private static let logoSmile = Path(svg: "M226 296 Q256 336 286 296")
    private static let logoWinkEye = Path(svg: "M268 264 Q286 242 304 264")

    /// لون العيون والفم
    static let ink = Color(hex: 0x3B1F3F)
    /// لون الخدود
    private static let blush = Color(hex: 0xF26B5B)

    var body: some View {
        Canvas { ctx, size in
            // نكبّر الرسمة من مساحة التصميم (٣٧٢ × ٣٧٢) ونوسّطها
            let s = min(size.width, size.height) / 372
            ctx.translateBy(x: (size.width - 372 * s) / 2, y: (size.height - 372 * s) / 2)
            ctx.scaleBy(x: s, y: s)
            ctx.translateBy(x: -70, y: -50)

            // الظل تحت النجمة
            ctx.fill(Self.star.offsetBy(dx: 0, dy: 14), with: .color(Color(hex: 0xD98B0B)))

            // النجمة بتدرّج دائري
            let gradient = Gradient(stops: [
                .init(color: Color(hex: 0xFFF3A8), location: 0),
                .init(color: Color(hex: 0xFFD43F), location: 0.5),
                .init(color: Color(hex: 0xF4A91A), location: 1),
            ])
            ctx.fill(Self.star, with: .radialGradient(gradient,
                                                       center: CGPoint(x: 203, y: 159),
                                                       startRadius: 0,
                                                       endRadius: 300))

            // اللمعة
            ctx.opacity = 0.8
            ctx.stroke(Self.shine, with: .color(.white), style: StrokeStyle(lineWidth: 16, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: 208, y: 190, width: 12, height: 12)), with: .color(.white))

            ctx.opacity = 1
            guard face != .plain else { return }

            // الخدود
            let isLogo = face == .logo || face == .logoWink
            ctx.opacity = isLogo ? 0.55 : 0.5
            ctx.fill(Path(ellipseIn: CGRect(x: isLogo ? 160 : 156, y: isLogo ? 288 : 290, width: 40, height: 24)), with: .color(Self.blush))
            ctx.fill(Path(ellipseIn: CGRect(x: isLogo ? 312 : 316, y: isLogo ? 288 : 290, width: 40, height: 24)), with: .color(Self.blush))
            ctx.opacity = 1

            drawEyes(in: &ctx)
            drawMouth(in: &ctx)
        }
        .accessibilityHidden(true)
    }

    /// عين مفتوحة فيها لمعة. `cx` هو منتصف العين، وتتحرك يمين ويسار مع `look`.
    private func openEye(cx: CGFloat, in ctx: inout GraphicsContext) {
        let x = cx + look * 12
        ctx.fill(Path(ellipseIn: CGRect(x: x - 13, y: 244, width: 26, height: 36)), with: .color(Self.ink))
        ctx.fill(Path(ellipseIn: CGRect(x: x - 9.5, y: 251.5, width: 9, height: 9)), with: .color(.white))
    }

    /// عين كبيرة مدوّرة (الصدمة)
    private func wideEye(cx: CGFloat, in ctx: inout GraphicsContext) {
        ctx.fill(Path(ellipseIn: CGRect(x: cx - 16, y: 240, width: 32, height: 42)), with: .color(Self.ink))
        ctx.fill(Path(ellipseIn: CGRect(x: cx - 11, y: 247, width: 11, height: 11)), with: .color(.white))
        ctx.fill(Path(ellipseIn: CGRect(x: cx + 3, y: 266, width: 5, height: 5)), with: .color(.white))
    }

    /// يرسم العيون حسب التعبير.
    private func drawEyes(in ctx: inout GraphicsContext) {
        let line = StrokeStyle(lineWidth: 11, lineCap: .round)
        switch face {
        case .sleepy:
            ctx.stroke(Self.closedLeftEye, with: .color(Self.ink), style: line)
            ctx.stroke(Self.closedRightEye, with: .color(Self.ink), style: line)
        case .happy, .excited:
            openEye(cx: 212, in: &ctx)
            openEye(cx: 300, in: &ctx)
        case .surprised:
            wideEye(cx: 212, in: &ctx)
            wideEye(cx: 300, in: &ctx)
        case .logo:
            openEye(cx: 212, in: &ctx)
            openEye(cx: 292, in: &ctx)
        case .logoWink:
            openEye(cx: 212, in: &ctx)
            ctx.stroke(Self.logoWinkEye, with: .color(Self.ink), style: StrokeStyle(lineWidth: 12, lineCap: .round))
        case .plain:
            break
        }
    }

    /// يرسم الفم حسب التعبير.
    private func drawMouth(in ctx: inout GraphicsContext) {
        switch face {
        case .happy:
            ctx.stroke(Self.bigSmile, with: .color(Self.ink), style: StrokeStyle(lineWidth: 11, lineCap: .round))
        case .sleepy:
            ctx.stroke(Self.smallSmile, with: .color(Self.ink), style: StrokeStyle(lineWidth: 10, lineCap: .round))
        case .excited:
            ctx.fill(Self.openMouth, with: .color(Self.ink))
        case .surprised:
            ctx.fill(Path(ellipseIn: CGRect(x: 241, y: 296, width: 30, height: 36)), with: .color(Self.ink))
            ctx.fill(Path(ellipseIn: CGRect(x: 248, y: 316, width: 16, height: 10)), with: .color(Color(hex: 0xF26B5B)))
        case .logo, .logoWink:
            ctx.stroke(Self.logoSmile, with: .color(Self.ink), style: StrokeStyle(lineWidth: 12, lineCap: .round))
        case .plain:
            break
        }
    }
}

#Preview {
    HStack {
        TaraView(face: .happy)
        TaraView(face: .sleepy)
        TaraView(face: .excited)
        TaraView(face: .surprised)
    }
    .frame(height: 80)
    .padding()
}
