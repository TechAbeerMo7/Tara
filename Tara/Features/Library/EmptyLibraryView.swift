// EmptyLibraryView.swift
// الحالات الفاضية: «المكتبة فاضية»، و`TaraEmptyState` الموحّد اللي تستخدمه كل الحالات الفاضية
// (المفضلة، وما لقينا نتائج، وبدون اتصال).

import SwiftUI

/// «المكتبة فاضية»: تارا نايمة تطفو وتتمايل، وفوقها حرفين «z» يطلعون ويختفون.
/// بدون زر، والرسالة توجّه المستخدم للخطوة الجاية.
struct EmptyLibraryView: View {
    var body: some View {
        TaraEmptyState(
            face: .sleepy,
            title: "لا توجد صور بعد",
            message: "وثّق تجاربك بالصور وارجع لها لاحقًا لذكرياتك هنا."
        ) {
            // نفس أماكن «z» في التصميم (داخل مربع ١٥٠ × ١٥٠)
            RisingSymbols(kind: .sleep, particles: [
                RisingParticle(x: 111, y: 24, delay: 0, size: 16),
                RisingParticle(x: 126, y: 11, delay: 1, size: 12),
            ])
        }
    }
}

/// حالة فاضية موحّدة لكل التطبيق: تارا تطفو، وعنوان ورسالة، وزر اختياري (دايمًا الزر الرئيسي).
struct TaraEmptyState<Decoration: View>: View {
    /// تعبير وجه تارا (نايمة، فرحانة، مصدومة...)
    var face: TaraFace
    /// العنوان العريض
    var title: LocalizedStringKey
    /// الجملة تحته
    var message: LocalizedStringKey
    /// نص الزر (`nil` = بدون زر)
    var buttonTitle: LocalizedStringKey? = nil
    /// وش يسوي الزر
    var action: () -> Void = {}
    /// تطفو تارا وتتمايل (لما تكون مصدومة تثبت مكانها)
    var floats = true
    /// زينة فوق تارا (حروف z، أو قلوب، أو علامات ؟)
    @ViewBuilder var decoration: () -> Decoration

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                if floats {
                    TaraView(face: face)
                        .frame(width: 120, height: 120)
                        .taraFloat()
                } else {
                    TaraView(face: face)
                        .frame(width: 120, height: 120)
                }
                decoration()
            }
            .frame(width: 150, height: 150)

            Text(title)
                .font(.title3.bold())
                .multilineTextAlignment(.center)
                .padding(.top, 20)

            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 6)

            if let buttonTitle {
                Button(action: action) {
                    Text(buttonTitle)
                        .frame(minWidth: 168)
                }
                .buttonStyle(TaraButtonStyle(kind: .primary))
                .padding(.top, 24)
            }
        }
        .padding(.horizontal, Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// نسخة بدون زينة: `TaraEmptyState(face:title:message:)` بدون ما نكتب `{ EmptyView() }`.
extension TaraEmptyState where Decoration == EmptyView {
    init(face: TaraFace, title: LocalizedStringKey, message: LocalizedStringKey,
         buttonTitle: LocalizedStringKey? = nil, action: @escaping () -> Void = {}) {
        self.init(face: face, title: title, message: message, buttonTitle: buttonTitle,
                  action: action) { EmptyView() }
    }
}

#Preview {
    EmptyLibraryView()
        .environment(\.layoutDirection, .rightToLeft)
}
