// TaraMotion.swift
// حركات تارا الهادية: الطفو، والنجوم اللي تلمع، والأشياء اللي تطلع لفوق (z، ؟، قلوب)،
// ونقاط التحميل، والشعلة. كلها تثبت لو «تقليل الحركة» مفعّل في إعدادات الجهاز.
// أغلبها تستخدم `TimelineView` اللي يعيد الرسم مع كل إطار، و`motionPhase` يحسب وين وصلت الحركة.

import SwiftUI

/// وين وصلت حركة متكررة: رقم من ٠ (أولها) إلى ١ (آخرها).
/// - Parameters:
///   - t: الوقت الحالي بالثواني
///   - period: مدة الدورة الوحدة بالثواني
///   - delay: تأخير البداية (عشان كل نجمة تلمع بوقت مختلف)
func motionPhase(_ t: TimeInterval, period: Double, delay: Double = 0) -> Double {
    let x = (t - delay).truncatingRemainder(dividingBy: period)
    return (x < 0 ? x + period : x) / period
}

// MARK: - الطفو

/// تطفو تارا ٦ نقاط لفوق وتحت ببطء، بدون ميلان ولا اهتزاز.
struct TaraFloat: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false

    func body(content: Content) -> some View {
        content
            .offset(y: up && !reduceMotion ? -6 : 0)
            .animation(reduceMotion ? nil : .easeInOut(duration: 2).repeatForever(autoreverses: true), value: up)
            .onAppear { up = true }
    }
}

extension View {
    func taraFloat() -> some View { modifier(TaraFloat()) }
}

// MARK: - نجوم تلمع

/// نقطة تلمع: تخفت وتكبر وتصغر كل ٢٫٤ ثانية.
struct Twinkle: Identifiable {
    let id = UUID()
    /// مكان النقطة (من اليسار، بنفس الإحداثيات اللي رسمناها في التصميم)
    var x: CGFloat
    var y: CGFloat
    /// قطر النقطة وهي بأكبر حجم
    var size: CGFloat = 6
    var color: Color = .white
    /// تأخير بداية اللمعة بالثواني
    var delay: Double = 0
    /// مدة اللمعة الوحدة بالثواني
    var period: Double = 2.4
}

/// مجموعة نقاط تلمع (نجوم الرئيسية، ونقاط «كفو عليك!» الملوّنة).
struct TwinkleField: View {
    /// النقاط اللي نرسمها
    let dots: [Twinkle]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { ctx, _ in
                for dot in dots {
                    let p = reduceMotion ? 0.5 : motionPhase(t, period: dot.period, delay: dot.delay)
                    let wave = (1 - cos(p * 2 * .pi)) / 2          // ٠ ← ١ ← ٠
                    let scale = 0.6 + 0.4 * wave
                    let r = dot.size * scale / 2
                    ctx.opacity = 0.25 + 0.75 * wave
                    ctx.fill(Path(ellipseIn: CGRect(x: dot.x - r, y: dot.y - r, width: r * 2, height: r * 2)),
                             with: .color(dot.color))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - أشياء تطلع لفوق (z، ؟، قلوب)

/// شي واحد يطلع لفوق: مكان بدايته وتأخيره وحجمه.
struct RisingParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    /// تأخير البداية بالثواني
    var delay: Double = 0
    /// حجم الخط أو الرمز
    var size: CGFloat = 16
}

/// حركة وحدة للحالات الفاضية كلها: الرمز يطلع لفوق ويكبر ويختفي كل ٣ ثواني.
/// اللي يتغيّر بس هو الرمز، فحطيناها في View وحدة بدل ثلاث.
struct RisingSymbols: View {
    enum Kind {
        /// حروف «z» فوق تارا النايمة (المكتبة الفاضية، بدون اتصال)
        case sleep
        /// علامات «؟» فوق تارا المصدومة (ما لقينا أنشطة)
        case question
        /// قلوب حمراء (المفضلة الفاضية)
        case heart
    }

    let kind: Kind
    let particles: [RisingParticle]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(particles) { item in
                    // p: وين وصلت الحركة (٠ → ١)، وe نفسها بس تبطّي في آخرها
                    let p = reduceMotion ? 0.3 : motionPhase(t, period: 3, delay: item.delay)
                    let e = 1 - pow(1 - p, 2)
                    symbol(size: item.size)
                        .rotationEffect(.degrees(kind == .question ? -12 + 24 * e : 0))
                        .scaleEffect(0.6 + 0.6 * e)
                        // يظهر بسرعة في أول ٢٠٪ من الحركة، وبعدها يختفي بالتدريج
                        .opacity(p < 0.2 ? p / 0.2 : (1 - p) / 0.8)
                        // حروف z تميل لليسار وهي طالعة، والباقي يطلع مستقيم
                        .position(x: item.x - (kind == .sleep ? 20 * e : 0), y: item.y - 60 * e)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        // الأماكن محسوبة من اليسار، فما نبيها تنعكس مع الاتجاه العربي
        .environment(\.layoutDirection, .leftToRight)
    }

    @ViewBuilder
    private func symbol(size: CGFloat) -> some View {
        switch kind {
        case .sleep:
            Text(verbatim: "z")
                .font(.system(size: size, weight: .bold))
                .foregroundStyle(Color(hex: 0x3B55A8))
        case .question:
            Text(verbatim: "؟")
                .font(.system(size: size, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.accent)
        case .heart:
            Image(systemName: "heart.fill")
                .font(.system(size: size))
                .foregroundStyle(Theme.heart)
        }
    }
}

// MARK: - نقاط التحميل

/// ثلاث نقاط بنفسجية تطلع وتنزل ورا بعض (وقت «تارا تدوّر على نشاط»).
struct LoadingDots: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    let p = reduceMotion ? 0.4 : motionPhase(t, period: 1.2, delay: Double(i) * 0.15)
                    // ٤٠٪: أعلى نقطة وأوضح لون
                    let k = p < 0.4 ? p / 0.4 : (p < 0.8 ? 1 - (p - 0.4) / 0.4 : 0)
                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 8, height: 8)
                        .opacity(0.25 + 0.75 * k)
                        .offset(y: -4 * k)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - الشعلة

/// شعلة السلسلة. تتراقص شوي (تطول وتقصر) لو `flicker` مفعّل.
struct FlameView: View {
    /// تتحرك الشعلة؟ (الشعلات الصغيرة في أيام الأسبوع ثابتة)
    var flicker = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// الشعلة الخارجية (برتقالي)، والداخلية (أصفر)
    private static let outer = Path(svg: "M32 4C40 20 58 30 58 50C58 66 46 78 32 78C18 78 6 66 6 50C6 38 14 30 20 24C20 34 24 40 30 42C28 28 30 16 32 4Z")
    private static let inner = Path(svg: "M32 40C38 48 44 54 44 62C44 70 38 76 32 76C26 76 20 70 20 62C20 54 28 50 32 40Z")

    var body: some View {
        TimelineView(.animation(paused: reduceMotion || !flicker)) { timeline in
            let p = (reduceMotion || !flicker) ? 0 : motionPhase(timeline.date.timeIntervalSinceReferenceDate, period: 1.6)
            let w = (1 - cos(p * 2 * .pi)) / 2
            Canvas { ctx, size in
                ctx.scaleBy(x: size.width / 64, y: size.height / 80)
                let gradient = Gradient(stops: [
                    .init(color: Color(hex: 0xFFC94A), location: 0),
                    .init(color: Color(hex: 0xF89777), location: 0.55),
                    .init(color: Color(hex: 0xEE6A45), location: 1),
                ])
                ctx.fill(Self.outer, with: .linearGradient(gradient, startPoint: CGPoint(x: 32, y: 4), endPoint: CGPoint(x: 32, y: 78)))
                ctx.fill(Self.inner, with: .color(Color(hex: 0xFFE58A)))
            }
            .scaleEffect(x: 1 - 0.04 * w, y: 1 + 0.05 * w, anchor: .bottom)
        }
        .aspectRatio(64 / 80, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
