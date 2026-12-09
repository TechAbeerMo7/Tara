// CelebrationView.swift
// شاشة «كفو عليك!» بعد إنهاء النشاط: تارا فرحانة، ونقاط ملوّنة تلمع، والسلسلة، وأزرار التوثيق.

import SwiftUI

/// «كفو عليك!»: بعد إنهاء النشاط. تنفتح كاملة الشاشة بحركة النظام.
/// لو جات من «اقترح لي نشاطًا»: بدل «لاحقًا» يطلع «لا أريد التوثيق» وبعدها تنفتح ورقة الاقتراح.
struct CelebrationView: View {
    @Environment(TaraStore.self) private var tara
    @Environment(AppRouter.self) private var router

    /// النقاط الملوّنة: نفس أماكنها وألوانها في التصميم. `static` عشان تنحسب مرة وحدة
    private static let confetti: [Twinkle] = {
        let colors: [UInt32] = [0x6546EC, 0xF89777, 0x67B8D6, 0xFFD43F, 0xD798C7]
        let spots: [(CGFloat, CGFloat, Double)] = [
            (178, 243, 0.2), (268, 325, 0.3), (33, 157, 0.8), (53, 271, 0.4), (207, 397, 0.6),
            (77, 211, 0.5), (351, 136, 1.6), (122, 262, 0.3), (344, 271, 1.7), (67, 313, 1.7),
            (366, 295, 0.8), (114, 250, 0.5), (68, 266, 1.9), (176, 403, 0.0), (316, 272, 1.4),
            (283, 282, 0.4), (329, 339, 0.6), (105, 354, 0.5),
        ]
        return spots.enumerated().map { i, s in
            Twinkle(x: s.0, y: s.1, size: 6, color: Color(hex: colors[i % colors.count]), delay: s.2, period: 2.6)
        }
    }()

    var body: some View {
        VStack(spacing: 0) {
            TaraView(face: .excited)
                .frame(width: 180, height: 180)
                .taraFloat()
                .padding(.top, 100)
                .accessibilityHidden(true)

            CelebrationMessage(activityName: tara.currentActivity?.name ?? "",
                               streak: max(1, tara.streak))
                .padding(.top, 44)

            Spacer()

            CelebrationActions(beforeSuggest: router.celebrationBeforeSuggest)
                .padding(.horizontal, 46)
                .padding(.bottom, 24)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .background {
            TwinkleField(dots: Self.confetti)
                .frame(width: 393, height: 852)
                .ignoresSafeArea()
        }
        .background(Color(.systemBackground))
    }
}

/// «كفو عليك!»، واسم النشاط، وكبسولة السلسلة.
private struct CelebrationMessage: View {
    /// اسم النشاط اللي خلّصه
    let activityName: String
    /// عدد أيام السلسلة بعد الإنهاء
    let streak: Int

    var body: some View {
        VStack(spacing: 6) {
            Text("كفو عليك!")
                .font(.title.bold())
                .accessibilityAddTraits(.isHeader)

            Text("خلّصت «\(activityName)»، تستاهل الفخر")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 6) {
                Text("سلسلتك: \(TaraText.streakDays(streak))")
                    .bold()
                FlameView(flicker: false)
                    .frame(width: 14, height: 17)
            }
            .font(.footnote)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Theme.card, in: .capsule)
            .padding(.top, 12)
        }
        .multilineTextAlignment(.center)
    }
}

/// «وثّق اللحظة» و«لاحقًا» (أو «لا أريد التوثيق»).
private struct CelebrationActions: View {
    /// `true` لو جات من «اقترح لي نشاطًا» (يتغيّر الزر الثاني)
    let beforeSuggest: Bool

    @Environment(TaraStore.self) private var tara
    @Environment(AppRouter.self) private var router

    var body: some View {
        VStack(spacing: Theme.Spacing.s) {
            Button("وثّق اللحظة") {
                router.closeCelebration { router.showsDocumentation = true }
            }
            .buttonStyle(.taraPrimary)

            if beforeSuggest {
                Button("لا أريد التوثيق") {
                    tara.clearActivity()
                    router.closeCelebration { router.showsPreferences = true }
                }
                .buttonStyle(.taraTinted)
            } else {
                Button("لاحقًا") { router.closeCelebration() }
                    .buttonStyle(.taraTinted)
            }
        }
    }
}

#Preview {
    CelebrationView()
        .environment(TaraStore())
        .environment(AppRouter())
}
