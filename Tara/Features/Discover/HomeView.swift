// HomeView.swift
// تبويب «اكتشف» والرئيسية: تارا والتدرّج وزر «اقترح لي نشاطًا»، والنشاط الحالي،
// وبطاقة السلسلة مع أيام الأسبوع، وأعمدة «تقدمك».

import SwiftUI

/// تبويب «اكتشف»: الرئيسية ← «أنشطة لك» ← «تفاصيل النشاط».
struct DiscoverTab: View {
    @Environment(AppRouter.self) private var router
    /// مساحة أسماء انتقال التكبير بين بطاقة النشاط وصفحة تفاصيله
    @Namespace private var zoom

    var body: some View {
        @Bindable var router = router

        NavigationStack(path: $router.discoverPath) {
            HomeView()
                .navigationDestination(for: DiscoverRoute.self) { route in
                    switch route {
                    case .results:
                        ResultsView()
                    case .activity(let id):
                        ActivityDetailView(activityID: id)
                            .zoomDestination(id: id, in: zoom)
                    }
                }
        }
        .environment(\.zoomNamespace, zoom)
    }
}

/// الرئيسية: تارا فوق التدرّج، والنشاط الحالي، والسلسلة، و«تقدمك».
struct HomeView: View {
    @Environment(TaraStore.self) private var tara

    /// كم سحب المستخدم الصفحة لتحت فوق أولها، عشان التدرّج يتمدد ويغطي الفراغ
    @State private var pull: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                HomeHero(pull: pull)

                Group {
                    if let activity = tara.currentActivity {
                        OngoingRow(activity: activity, isDone: tara.status == .done(activity.id))
                            .transition(.opacity)
                    }

                    StreakCard()

                    VStack(alignment: .leading, spacing: 10) {
                        Text("تقدمك")
                            .font(.title3.bold())
                            .accessibilityAddTraits(.isHeader)
                        Text("نسبة الأنشطة اللي جرّبتها من كل تصنيف")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        ProgressBars()
                            .padding(.top, 4)
                    }
                }
                .padding(.horizontal, Theme.Spacing.l)
            }
            .padding(.bottom, Theme.Spacing.xl)
            .animation(.tara, value: tara.status)
        }
        .ignoresSafeArea(edges: .top)
        .onScrollGeometryChange(for: CGFloat.self) { geo in
            geo.contentOffset.y + geo.contentInsets.top
        } action: { _, offset in
            pull = max(0, -offset)
        }
        .background(Color(.systemBackground))
        // الشريط العلوي موجود بس شفاف فوق التدرّج، عشان التنقل يكون ثابت بين الصفحات
        .navigationTitle("اكتشف")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1) }
        }
    }
}

/// تارا فوق التدرّج، و«وش ودّك تجرّب اليوم؟»، وزر «اقترح لي نشاطًا».
private struct HomeHero: View {
    /// كم سحب المستخدم لتحت (التدرّج يطول بنفس المقدار)
    let pull: CGFloat

    @Environment(ActivityStarter.self) private var starter

    /// ارتفاع منطقة التدرّج
    private let height: CGFloat = 346

    var body: some View {
        VStack(spacing: 0) {
            TaraView(face: .happy)
                .frame(width: 140, height: 140)
                .shadow(color: Color(hex: 0x3A2F78).opacity(0.22), radius: 9, y: 12)
                .taraFloat()
                .padding(.top, 62)
                .accessibilityLabel(Text("تارا"))

            Text("وش ودّك تجرّب اليوم؟")
                .font(.title.bold())
                .foregroundStyle(Theme.ink)
                .environment(\.colorScheme, .light)
                .multilineTextAlignment(.center)
                .padding(.top, 22)
                .accessibilityAddTraits(.isHeader)

            Button("اقترح لي نشاطًا") { starter.suggest() }
                .buttonStyle(TaraButtonStyle(kind: .primary))
                .padding(.top, 14)
                // ظل تحت الزر عشان يبرز فوق التدرّج
                .shadow(color: .black.opacity(0.35), radius: 12, x: 0, y: 5)
        }
        .padding(.horizontal, Theme.Spacing.l)
        .frame(maxWidth: .infinity)
        .frame(height: height, alignment: .top)
        // التدرّج يتمدد لفوق لما يسحب المستخدم لتحت، فما يطلع فراغ أبيض
        .background(alignment: .bottom) {
            Theme.fresh
                .overlay {
                    TwinkleField(dots: [
                        Twinkle(x: 93, y: 99, delay: 0),
                        Twinkle(x: 293, y: 77, delay: 0.8),
                        Twinkle(x: 309, y: 199, delay: 1.5),
                        Twinkle(x: 69, y: 209, delay: 1.1),
                    ])
                    .frame(width: 393, height: height)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                }
                .frame(height: height + pull)
                // التدرّج يتلاشى تحت بالتدريج في خلفية الصفحة، بدل ما ينتهي بخط واضح
                .mask {
                    LinearGradient(
                        stops: [
                            .init(color: .black, location: 0),
                            .init(color: .black, location: 0.65),
                            .init(color: .clear, location: 1),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
        }
    }
}

// MARK: - النشاط الحالي

/// «● جارٍ الآن» مع «أنهيته»، أو «● تم الانتهاء» مع «وثّق اللحظة».
struct OngoingRow: View {
    /// النشاط الحالي
    let activity: Activity
    /// `true` = «تم الانتهاء» (للحين ما وثّقه)، و`false` = «جارٍ الآن»
    let isDone: Bool

    @Environment(TaraStore.self) private var tara
    @Environment(AppRouter.self) private var router

    var body: some View {
        HStack(spacing: Theme.Spacing.m) {
            ActivityImage(name: activity.imageName)
                .frame(width: 44, height: 44)
                .clipShape(.circle)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Circle().frame(width: 6, height: 6)
                    Text(isDone ? "تم الانتهاء" : "جارٍ الآن")
                }
                .font(.caption.bold())
                .foregroundStyle(isDone ? Theme.success : Theme.danger)

                Text(activity.name)
                    .font(.headline)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)

            Button(isDone ? "وثّق اللحظة" : "أنهيته") {
                if isDone {
                    router.showsDocumentation = true
                } else {
                    tara.finish()
                    router.celebrate(beforeSuggest: false)
                }
            }
            .buttonStyle(.taraSmall)
        }
        .padding(.horizontal, Theme.Spacing.l)
        .padding(.vertical, Theme.Spacing.m)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}

// MARK: - السلسلة

/// الشعلة وعدد الأيام، وأيام الأسبوع: شعلة لكل يوم من السلسلة، ودائرة لليوم لو ما خلّص فيه نشاط.
struct StreakCard: View {
    @Environment(TaraStore.self) private var tara

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: Theme.Spacing.m) {
                FlameView(flicker: tara.streak > 0)
                    .frame(width: 36, height: 46)
                    .saturation(tara.streak > 0 ? 1 : 0)
                    .opacity(tara.streak > 0 ? 1 : 0.5)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.title3.bold())
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            WeekStrip(streak: tara.streak, doneToday: tara.doneToday)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.l)
        .padding(.vertical, 14)
        // بدون خلفية: البطاقة على خلفية الصفحة مباشرة
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// العنوان: عدد الأيام، أو «ابدأ سلسلتك اليوم» للجديد، أو «ابدأ سلسلة جديدة» لو انقطعت
    private var title: String {
        if tara.streak > 0 { return TaraText.streakDays(tara.streak) }
        return tara.isNewUser ? String(localized: "ابدأ سلسلتك اليوم") : String(localized: "ابدأ سلسلة جديدة")
    }

    /// الجملة تحت العنوان حسب حالة السلسلة
    private var subtitle: String {
        if tara.isNewUser { return String(localized: "خلّص أول نشاط وولّع أول شعلة") }
        if tara.streak == 0 { return String(localized: "انقطعت سلسلتك، خلّص نشاط اليوم وابدأ من جديد") }
        return tara.doneToday
            ? String(localized: "كفو! سلسلتك مستمرة اليوم")
            : String(localized: "خلّص نشاط اليوم عشان ما تنقطع سلسلتك")
    }
}

/// أيام الأسبوع من الأحد للسبت.
private struct WeekStrip: View {
    /// عدد أيام السلسلة
    let streak: Int
    /// هل خلّص المستخدم نشاط اليوم؟
    let doneToday: Bool

    /// أول حرف من كل يوم: الأحد، الإثنين، ... السبت
    private static let letters = ["ح", "ن", "ث", "ر", "خ", "ج", "س"]
    /// اليوم في الأسبوع: ٠ = الأحد
    private var today: Int { Calendar.current.component(.weekday, from: .now) - 1 }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { day in
                VStack(spacing: 4) {
                    marker(for: day)
                        .frame(height: 24, alignment: .bottom)
                    Text(Self.letters[day])
                        .font(.caption)
                        .fontWeight(day == today ? .bold : .regular)
                        .foregroundStyle(day == today ? .primary : .secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    /// يوم من السلسلة لو هو اليوم وخلّص فيه، أو قبل اليوم وداخل عدد أيام السلسلة.
    private func isLit(_ day: Int) -> Bool {
        if day == today { return doneToday }
        let daysAgo = today - day
        let earlier = doneToday ? streak - 1 : streak
        return daysAgo > 0 && daysAgo <= earlier
    }

    /// علامة اليوم: شعلة لو من السلسلة، ودائرة بنفسجية لليوم، ودائرة رمادية لباقي الأيام.
    @ViewBuilder
    private func marker(for day: Int) -> some View {
        if isLit(day) {
            FlameView(flicker: false)
                .frame(width: 18, height: 22)
        } else if day == today {
            Circle()
                .strokeBorder(Theme.accent, lineWidth: 2)
                .frame(width: 22, height: 22)
        } else {
            Circle()
                .fill(Color.primary.opacity(0.06))
                .frame(width: 22, height: 22)
        }
    }
}

// MARK: - التقدم

/// «تقدمك»: لكل تصنيف نسبة الأنشطة اللي خلّصها المستخدم منه.
struct ProgressBars: View {
    @Environment(TaraStore.self) private var tara

    /// طول العمود كامل (١٠٠٪)
    private let barHeight: CGFloat = 90

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.m) {
            ForEach(Theme.categories, id: \.self) { category in
                let percent = Int((tara.progress(in: category) * 100).rounded())
                let color = Theme.categoryColor(category)

                VStack(spacing: 6) {
                    Text("\(percent.arabic)٪")
                        .font(.caption.bold())
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(color.opacity(0.15))
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(color)
                            .frame(height: barHeight * CGFloat(percent) / 100)
                    }
                    .frame(width: 36, height: barHeight)
                    Text(category)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("\(category): \(percent.arabic)٪"))
            }
        }
        .animation(.tara, value: tara.completed)
    }
}

#Preview {
    NavigationStack { HomeView() }
        .environment(TaraStore())
        .environment(AppRouter())
        .environment(ActivityStarter())
}
