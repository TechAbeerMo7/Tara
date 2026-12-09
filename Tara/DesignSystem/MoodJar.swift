// MoodJar.swift
// رسمة برطمان الشعور (استمتعت / عادي / لم أستمتع)، تُرسم بالكود بـ Canvas.

import SwiftUI

/// برطمان الشعور، رسمناه في أول نسخة من تصميمنا (مساحة الرسم ٦٤ × ٧٠)،
/// وألوانه من ألوان تارا: غطاء أصفر مثل نجمة تارا، وخط بنفسجي غامق، ونجوم بألوان التطبيق. وداخله:
/// - استمتعت: خمس نجوم ملوّنة
/// - عادي: نجمة وحدة ونقطتين
/// - لم أستمتع: عنكبوت صغير معلّق بخيط
struct MoodJar: View {
    /// الشعور اللي نرسم برطمانه
    let mood: Mood
    /// ارتفاع البرطمان بالنقاط، والعرض يتحسب من النسبة (٦٤ × ٧٠)
    var height: CGFloat = 44

    /// لون الخطوط الغامق
    private static let ink = Color(hex: 0x3B3A55)
    /// شكل جسم البرطمان (من تصميمنا)
    private static let body = Path(svg: "M14 18 L50 18 C54 18 56 21 56 25 L56 55 C56 61 52 65 46 65 L18 65 C12 65 8 61 8 55 L8 25 C8 21 10 18 14 18 Z")

    var body: some View {
        Canvas { ctx, size in
            // نكبّر الرسمة من مساحة التصميم (٧٠ نقطة طول) لحجم العرض
            let s = size.height / 70
            ctx.scaleBy(x: s, y: s)

            // الجسم بتدرّج من لون الشعور للأبيض
            ctx.fill(Self.body, with: .linearGradient(Gradient(colors: [tint, .white]),
                                                      startPoint: CGPoint(x: 8, y: 0), endPoint: CGPoint(x: 56, y: 0)))
            ctx.stroke(Self.body, with: .color(Self.ink), lineWidth: 2.2)

            drawInside(&ctx)

            // لمعة على الجسم
            var shine = ctx
            shine.opacity = 0.9
            shine.stroke(Path(svg: "M14 27 L14 47"), with: .color(.white),
                         style: StrokeStyle(lineWidth: 3.5, lineCap: .round))

            // الغطاء ولمعته
            let lid = Path(roundedRect: CGRect(x: 15, y: 6, width: 34, height: 10), cornerRadius: 3.5)
            ctx.fill(lid, with: .linearGradient(Gradient(colors: [Color(hex: 0xFFE58A), Color(hex: 0xFFD43F)]),
                                                startPoint: CGPoint(x: 0, y: 6), endPoint: CGPoint(x: 0, y: 16)))
            ctx.stroke(lid, with: .color(Self.ink), lineWidth: 2.2)
            var lidShine = ctx
            lidShine.opacity = 0.7
            lidShine.stroke(Path(svg: "M20 11 L32 11"), with: .color(.white),
                            style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        .frame(width: height * 64 / 70, height: height)
        .accessibilityElement()
        .accessibilityLabel(Text(mood.title))
    }

    /// لون جسم البرطمان حسب الشعور
    private var tint: Color {
        switch mood {
        case .loved: Color(hex: 0xF0EDFE)
        case .neutral: Color(hex: 0xEAF6FB)
        case .disliked: Color(hex: 0xEEEEF3)
        }
    }

    /// يرسم نجمة من نص نقاط مثل "25.0,45.0 26.9,49.5 ..." بلون معيّن.
    private func star(_ points: String, _ color: UInt32, in ctx: inout GraphicsContext) {
        let pts = points.split(separator: " ").compactMap { pair -> CGPoint? in
            let xy = pair.split(separator: ",").compactMap { Double($0) }
            return xy.count == 2 ? CGPoint(x: xy[0], y: xy[1]) : nil
        }
        let path = Path(polygon: pts)
        ctx.fill(path, with: .color(Color(hex: color)))
        ctx.stroke(path, with: .color(Color(hex: color)), style: StrokeStyle(lineWidth: 1.5, lineJoin: .round))
    }

    /// يرسم اللي داخل البرطمان حسب الشعور.
    private func drawInside(_ ctx: inout GraphicsContext) {
        switch mood {
        case .loved:
            star("25.0,45.0 26.9,49.5 31.7,49.8 28.0,53.0 29.1,57.7 25.0,55.1 20.9,57.7 22.0,53.0 18.3,49.8 23.1,49.5", 0xFFD43F, in: &ctx)
            star("40.0,41.5 41.7,45.6 46.2,46.0 42.8,48.9 43.8,53.3 40.0,50.9 36.2,53.3 37.2,48.9 33.8,46.0 38.3,45.6", 0xF89777, in: &ctx)
            star("32.0,29.5 33.7,33.6 38.2,34.0 34.8,36.9 35.8,41.3 32.0,38.9 28.2,41.3 29.2,36.9 25.8,34.0 30.3,33.6", 0x6546EC, in: &ctx)
            star("21.0,29.0 22.1,31.5 24.8,31.8 22.7,33.6 23.4,36.2 21.0,34.8 18.6,36.2 19.3,33.6 17.2,31.8 19.9,31.5", 0xD798C7, in: &ctx)
            star("44.0,55.0 45.1,57.5 47.8,57.8 45.7,59.6 46.4,62.2 44.0,60.8 41.6,62.2 42.3,59.6 40.2,57.8 42.9,57.5", 0x67B8D6, in: &ctx)

        case .neutral:
            star("32.0,42.5 34.0,47.3 39.1,47.7 35.2,51.0 36.4,56.1 32.0,53.4 27.6,56.1 28.8,51.0 24.9,47.7 30.0,47.3", 0xFFD43F, in: &ctx)
            let dot = Color(hex: 0x9AAAE6)
            ctx.fill(Path(ellipseIn: CGRect(x: 20, y: 54, width: 4, height: 4)), with: .color(dot))
            ctx.fill(Path(ellipseIn: CGRect(x: 41, y: 34, width: 4, height: 4)), with: .color(dot))

        case .disliked:
            ctx.stroke(Path(svg: "M24 36 L18 32 M24 42 L17 42 M24 48 L18 52 M40 36 L46 32 M40 42 L47 42 M40 48 L46 52 M32 19 L32 31"),
                       with: .color(Self.ink), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: 24, y: 33, width: 16, height: 18)), with: .color(Self.ink))
            ctx.fill(Path(ellipseIn: CGRect(x: 27.4, y: 38.4, width: 3.2, height: 3.2)), with: .color(.white))
            ctx.fill(Path(ellipseIn: CGRect(x: 33.4, y: 38.4, width: 3.2, height: 3.2)), with: .color(.white))
        }
    }
}

#Preview {
    HStack(spacing: 24) {
        ForEach(Mood.allCases) { mood in
            VStack(spacing: 6) {
                MoodJar(mood: mood, height: 56)
                Text(mood.title).font(.caption)
            }
        }
    }
    .padding()
    .environment(\.layoutDirection, .rightToLeft)
}
