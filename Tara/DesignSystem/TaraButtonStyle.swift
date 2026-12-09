// TaraButtonStyle.swift
// شكل أزرار تارا (الكبسولة) بأحجامها الأربعة، وزر القلب للمفضلة.

import SwiftUI

/// أزرار تارا الكبسولة، حددنا لها أربع أنواع بس عشان تكون كل الأزرار موحّدة:
/// - primary: بنفسجي والنص أبيض، ارتفاع ٥٠ (الإجراء الرئيسي)
/// - tinted: رمادي iOS والنص بلون النص الأساسي، ارتفاع ٥٠ (إجراء ثانوي)
/// - small: بنفسجي، ارتفاع ٣٢ (داخل الصفوف بس، مثل «أنهيته»)
/// - smallSoft: بنفسجي فاتح والكلام غامق، ارتفاع ٣٢ (زر «ابدأ» في بطاقات الأنشطة)
/// القاعدة: زر رئيسي واحد في كل صفحة، والثانوي tinted بنفس المقاس.
/// الضغط يخفّف الشفافية مثل أزرار iOS، والزر المعطّل يصير باهت.
struct TaraButtonStyle: ButtonStyle {
    /// نوع الزر (الشرح فوق)
    enum Kind { case primary, tinted, small, smallSoft }

    /// نوع الزر
    var kind: Kind = .primary
    /// يمتد الزر بعرض الشاشة كله
    var fullWidth = false

    /// هل الزر مفعّل؟ (يجي من `.disabled()`)
    @Environment(\.isEnabled) private var isEnabled

    /// يرسم الزر. `configuration.isPressed` تكون `true` وقت الضغط.
    func makeBody(configuration: Configuration) -> some View {
        let isSmall = kind == .small || kind == .smallSoft
        let isFilled = kind == .primary || kind == .small

        configuration.label
            .font(isSmall ? .footnote.weight(.semibold) : .headline)
            .lineLimit(1)
            .padding(.horizontal, isSmall ? 14 : 24)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(height: isSmall ? 32 : 50)
            .foregroundStyle(isFilled ? Color.white : Color.primary)
            .background(isFilled ? Theme.accent : (kind == .smallSoft ? Theme.accentSoft : Theme.secondaryFill), in: .capsule)
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
            .contentShape(.capsule)
            // مساحة لمس ٤٤ نقطة على الأقل حتى للأزرار الصغيرة
            .frame(minHeight: 44)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// اختصارات عشان نكتب `.buttonStyle(.taraPrimary)` بدل `TaraButtonStyle(kind: .primary, fullWidth: true)`.
extension ButtonStyle where Self == TaraButtonStyle {
    /// الزر الرئيسي بعرض كامل
    static var taraPrimary: TaraButtonStyle { TaraButtonStyle(kind: .primary, fullWidth: true) }
    /// الزر الثانوي بعرض كامل
    static var taraTinted: TaraButtonStyle { TaraButtonStyle(kind: .tinted, fullWidth: true) }
    /// الزر الصغير داخل الصفوف
    static var taraSmall: TaraButtonStyle { TaraButtonStyle(kind: .small) }
}

/// زر القلب (المفضلة): دائرة بيضاء وقلب أحمر لما يكون مضاف.
/// يتبدّل الرمز بحركة النظام بدون نبض.
struct HeartButton: View {
    /// هل النشاط في المفضلة؟
    let isOn: Bool
    /// قطر الدائرة البيضاء (مساحة اللمس ٤٤ نقطة دايمًا)
    var size: CGFloat = 32
    /// وش يصير لما ينضغط
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isOn ? "heart.fill" : "heart")
                .font(.system(size: size * 0.45, weight: .semibold))
                .foregroundStyle(isOn ? Theme.heart : Theme.ink)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: size, height: size)
                .background(.white, in: .circle)
                .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
                .frame(width: 44, height: 44)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(isOn ? "إزالة من المفضلة" : "أضف للمفضلة"))
    }
}
