// TaraSplashView.swift
// شاشة البداية: تارا تغمز وتصير نقطة حرف «ت»، وتنكتب «تارا» حرف حرف، وبعدها تفتح الرئيسية.
// كل الحركة محسوبة من الوقت (`TimelineView`)، و`p` هو وين وصلت الحركة من ٠ إلى ١.

import SwiftUI

/// شاشة البداية، بنيناها من تصميمنا لشاشة البداية بنفس التوقيت (٤٫٤ ثانية):
/// ١) ٠–١٢٪: تارا تظهر كبيرة (١٦٠٪) يسار الشاشة شوي وتكبر من ٩٢٪ لحجمها
/// ٢) ١٨٪: تغمز وتبقى غامزة
/// ٣) ٢٦–٤١٪: تتحرك لمكانها وتصير نقطة حرف الـ«ت»
/// ٤) ٤١–٤٨٪: تطلع النجمة الصغيرة (النقطة الثانية)
/// ٥) ٤٧–٧٣٪: تنكتب «تارا» بخط هندسي سميك: «تا» ثم «ر» ثم «ا»، بلون كريمي وظل خوخي
/// ٦) ٧٥–٨٥٪: تطلع تحت الشعار «كل يوم فرصة لتجربة جديدة»
/// ٧) ٩٥٪: تختفي وتفتح الرئيسية (أو بضغطة)
struct TaraSplashView: View {
    /// ينادى لما تخلص الشاشة (أو يضغط المستخدم)، عشان تختفي
    let onFinish: () -> Void

    /// «تقليل الحركة» مفعّل؟ لو نعم نعرض الشعار مكتمل مباشرة
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// وقت بداية الحركة
    @State private var start = Date.now
    /// خلصت؟ (عشان ما ننادي `onFinish` مرتين)
    @State private var finished = false

    /// مدة الحركة كاملة بالثواني
    private let duration = 4.4

    // مساحة الرسم ٣٠٠ × ٢٣٠، معروضة أصغر من التصميم (٢٥٥ نقطة بدل ٣٤٠) عشان تبان متوسطة ومرتاحة
    private let logoSize = CGSize(width: 255, height: 196)
    /// نسبة التكبير من مساحة التصميم (٣٠٠) لحجم العرض
    private var k: CGFloat { logoSize.width / 300 }

    // الحروف الثلاث (من تصميمنا)
    private static let strokeTaAlef = Path(svg: "M252 152 H190 Q178 152 178 140 V34")
    private static let strokeRa = Path(svg: "M124 124 V148 Q124 192 84 196")
    // الألف الأخيرة أقرب للراء (قرّبناها لأنها كانت بعيدة مره في التصميم الأول)
    private static let strokeAlef = Path(svg: "M58 34 V146")

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(paused: finished || reduceMotion)) { timeline in
                let t = reduceMotion ? duration * 0.9 : timeline.date.timeIntervalSince(start)
                let p = min(max(t / duration, 0), 1)

                let logoY = geo.size.height * 0.47 - (120 - 115) * k
                // الجملة تطلع بعد ما تنكتب «تارا» (من ٧٥٪ لـ ٨٥٪)
                let tagline = clamp((p - 0.75) / 0.10)

                ZStack {
                    logo(at: p)
                        .frame(width: logoSize.width, height: logoSize.height)
                        // نوسّط كلمة «تارا» نفسها (الحروف من ٤٢ إلى ٢٦٨ داخل مساحة الرسم، يعني مركزها ١٥٥)،
                        // والنجمتين فوق الـ«ت» مثل التصميم
                        .position(x: geo.size.width / 2 - (155 - 150) * k,
                                  y: logoY)

                    // تحت الشعار، بالوسط
                    Text("كل يوم فرصة لتجربة جديدة")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .shadow(color: Color(hex: 0x3A2F78).opacity(0.25), radius: 6, y: 3)
                        .opacity(reduceMotion ? 1 : tagline)
                        .position(x: geo.size.width / 2,
                                  y: logoY + (221 - 115) * k + 28)
                }
                .onChange(of: p >= 0.95) { _, done in
                    if done { finish() }
                }
            }
        }
        .background(Theme.fresh)
        .ignoresSafeArea()
        // الإحداثيات من التصميم، فالشاشة كلها من اليسار لليمين عشان ما تنعكس
        .environment(\.layoutDirection, .leftToRight)
        .contentShape(.rect)
        .onTapGesture { finish() }
        .task {
            // احتياط: لو لأي سبب ما خلصت الحركة
            try? await Task.sleep(for: .seconds(reduceMotion ? 1.5 : duration + 0.5))
            finish()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("تارا، كل يوم فرصة لتجربة جديدة"))
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text("اضغط لفتح تارا"))
    }

    // MARK: الشعار

    /// الشعار عند لحظة `p` من الحركة: الحروف وتارا والنجمة الصغيرة.
    private func logo(at p: Double) -> some View {
        // حركة تارا
        let appear = easeOut(clamp(p / 0.12))
        let move = easeInOutCubic(clamp((p - 0.26) / 0.15))
        let starScale = (0.92 + 0.08 * appear) * (1.6 - 0.6 * move)
        let starOffset = CGSize(width: -71 * k * (1 - move), height: 24 * k * (1 - move))
        let isWinking = p >= 0.185

        // النجمة الصغيرة
        let buddy = easeOut(clamp((p - 0.41) / 0.07))

        // الحروف
        let w1 = draw(clamp((p - 0.47) / 0.12))
        let w2 = draw(clamp((p - 0.595) / 0.065))
        let w3 = draw(clamp((p - 0.665) / 0.065))

        return ZStack(alignment: .topLeading) {
            Canvas { ctx, _ in
                ctx.scaleBy(x: k, y: k)
                let style = StrokeStyle(lineWidth: 32, lineCap: .round, lineJoin: .round)
                let strokes = [(Self.strokeTaAlef, w1), (Self.strokeRa, w2), (Self.strokeAlef, w3)]

                // الظل الخوخي تحت الحروف
                for (path, progress) in strokes where progress > 0 {
                    ctx.stroke(path.trimmedPath(from: 0, to: progress).offsetBy(dx: 0, dy: 9),
                               with: .color(Color(hex: 0xE2A27C)), style: style)
                }
                // الحروف بالكريمي
                for (path, progress) in strokes where progress > 0 {
                    ctx.stroke(path.trimmedPath(from: 0, to: progress),
                               with: .color(Color(hex: 0xFFF4EA)), style: style)
                }
            }

            // تارا = نقطة الـ«ت» الأولى
            TaraView(face: isWinking ? .logoWink : .logo)
                .frame(width: 372 * 0.24 * k, height: 372 * 0.24 * k)
                .rotationEffect(.degrees(-8))
                .scaleEffect(starScale)
                .opacity(appear)
                .offset(starOffset)
                .position(x: 221 * k, y: 96 * k)

            // النجمة الصغيرة = نقطة الـ«ت» الثانية
            TaraView(face: .plain)
                .frame(width: 372 * 0.105 * k, height: 372 * 0.105 * k)
                .rotationEffect(.degrees(-8))
                .scaleEffect(0.6 + 0.4 * buddy)
                .opacity(buddy)
                .position(x: 266 * k, y: 46 * k)
        }
        // الإحداثيات من التصميم، فما نبيها تنعكس مع الاتجاه العربي
        .environment(\.layoutDirection, .leftToRight)
    }

    /// ينهي الشاشة مرة وحدة بس.
    private func finish() {
        guard !finished else { return }
        finished = true
        onFinish()
    }

    // MARK: منحنيات الحركة

    /// يحصر الرقم بين ٠ و١
    private func clamp(_ x: Double) -> Double { min(max(x, 0), 1) }
    /// حركة تبدأ سريعة وتهدّي في آخرها
    private func easeOut(_ x: Double) -> Double { 1 - pow(1 - x, 3) }
    /// حركة تبدأ هادية وتسرع بالنص وتهدّي في آخرها
    private func easeInOutCubic(_ x: Double) -> Double {
        x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2
    }
    /// منحنى الكتابة: يبدأ هادي ويسرع بالنص ويهدّي في آخره
    private func draw(_ x: Double) -> CGFloat {
        CGFloat(x < 0.5 ? 2 * x * x : 1 - pow(-2 * x + 2, 2) / 2)
    }
}

#Preview {
    TaraSplashView { }
}
