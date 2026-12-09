// PreferencesSheet.swift
// ورقة «اقترح لي نشاطًا»: المستخدم يختار طاقته وميزانيته وعدد الأشخاص، وبعدها «اعرض الأنشطة».
// الاختيارات تنحفظ مباشرة في `TaraStore.preferences`.

import SwiftUI

/// «اقترح لي نشاطًا»: ورقة من تحت بأسلوب iOS.
/// مستوى الطاقة والأشخاص بأزرار iOS المقسّمة (Segmented)، والميزانية بشريط iOS (Slider)
/// والمبلغ فوق الدائرة، وزر «اعرض الأنشطة» تحت.
struct PreferencesSheet: View {
    @Environment(TaraStore.self) private var tara
    @Environment(AppRouter.self) private var router
    /// يسكّر الورقة
    @Environment(\.dismiss) private var dismiss
    /// ارتفاع المحتوى، عشان الورقة تاخذ قده بالضبط (`fittedSheet`)
    @State private var contentHeight: CGFloat = 0

    var body: some View {
        @Bindable var tara = tara

        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                section("مستوى الطاقة") {
                    Picker("مستوى الطاقة", selection: $tara.preferences.energy) {
                        ForEach(Energy.allCases) { energy in
                            Text(energy.title).tag(energy)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                section("الميزانية") {
                    BudgetSlider(value: $tara.preferences.budget)
                }

                section("عدد الأشخاص") {
                    Picker("عدد الأشخاص", selection: $tara.preferences.people) {
                        Text(verbatim: "١").tag(1)
                        Text(verbatim: "٢").tag(2)
                        // في الواجهة العربية «٣+» تنعرض «+٣»
                        Text(verbatim: "٣+").tag(3)
                    }
                    .pickerStyle(.segmented)
                }

                Button("اعرض الأنشطة") {
                    router.searchActivities()
                }
                .buttonStyle(.taraPrimary)
                .padding(.top, Theme.Spacing.xl)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, Theme.Spacing.l)
            .measureHeight($contentHeight)
            .frame(maxHeight: .infinity, alignment: .top)
            .navigationTitle("اقترح لي نشاطًا")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() } label: {
                        Label("إغلاق", systemImage: "xmark")
                    }
                }
            }
        }
        .fittedSheet(contentHeight: contentHeight)
        .presentationDragIndicator(.visible)
        // خلفية بيضاء ثابتة (مو زجاجية شفافة)، وتصير سوداء في الوضع الداكن
        .presentationBackground(Color(.systemBackground))
    }

    /// قسم بعنوان صغير رمادي فوقه (مثل «الميزانية»)، وتحته المحتوى.
    private func section<Content: View>(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
            content()
        }
        .padding(.top, 20)
    }
}

/// شريط الميزانية: من مجاني إلى +٣٠٠ برمز الريال، والمبلغ يطلع فوق الدائرة.
struct BudgetSlider: View {
    /// الميزانية بالريال (Binding لأن القيمة محفوظة في `TaraStore`)
    @Binding var value: Double

    /// من مجاني إلى ٣٠٠ (و٣٠٠ تعني «٣٠٠ أو أكثر»)
    private let range: ClosedRange<Double> = 0...300

    /// للـ VoiceOver
    private var label: String {
        if value == 0 { return String(localized: "مجاني") }
        if value >= 300 { return "\(300.arabic) ريال أو أكثر" }
        return "\(Int(value).arabic) ريال"
    }

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                // نحرك المبلغ مع الدائرة (من اليمين لأن الاتجاه عربي)
                let fraction = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
                let thumb: CGFloat = 28
                let x = thumb / 2 + (geo.size.width - thumb) * fraction
                PriceView(price: Int(value), orMore: value >= 300)
                    .font(.caption.bold())
                    .foregroundStyle(Theme.accentInk)
                    .fixedSize()
                    .position(x: x, y: 10)
            }
            .frame(height: 20)

            Slider(value: $value, in: range, step: 10)
                .accessibilityLabel(Text("الميزانية بالريال"))
                .accessibilityValue(Text(label))

            HStack {
                Text("مجاني")
                Spacer()
                PriceView(price: 300, orMore: true)
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.small, style: .continuous))
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        PreferencesSheet()
    }
    .environment(TaraStore())
    .environment(AppRouter())
    .environment(\.layoutDirection, .rightToLeft)
}
