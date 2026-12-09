// Theme.swift
// مكان واحد لكل ألوان تارا ومسافاتها وحركتها وشكل البطاقة، عشان التطبيق كله يكون متناسق.
// الألوان نفسها في Assets.xcassets، و`Color(.accent)` مثلًا يجيب اللون اللي اسمه AccentColor هناك
// (Xcode يولّد هذي الأسماء تلقائيًا).

import SwiftUI

/// ألوان تارا ومسافاتها. الألوان في Assets.xcassets (فيها نسخة للوضع الداكن).
enum Theme {
    /// البنفسجي: الأزرار الرئيسية والتمييز
    static let accent = Color(.accent)
    /// بنفسجي فاتح: خلفية الاختيار والأزرار الناعمة
    static let accentSoft = Color(.accentSoft)
    /// بنفسجي غامق: نص فوق البنفسجي الفاتح
    static let accentInk = Color(.accentInk)

    /// خلفية البلاطات الصغيرة (السلسلة، النشاط الجاري، المعلومات، الحقول)
    static let card = Color(.card)
    /// خلفية الأزرار الثانوية والشرائح غير المختارة
    static let secondaryFill = Color(.secondarySystemFill)
    /// لون النص الغامق فوق الخلفيات الفاتحة الثابتة (التدرّج والقلب الأبيض)
    static let ink = Color(.ink)

    // ألوان الحالات (الإشعارات)
    static let success = Color(.success)
    static let danger = Color(.danger)
    static let neutral = Color(.neutral)
    static let info = Color(.info)
    static let warning = Color(.warning)
    static let heart = Color(.heart)

    /// التدرّج المنعش (خلفية الرئيسية وشاشة البداية)
    static let fresh = LinearGradient(
        stops: [
            .init(color: Color(hex: 0x7FC4E4), location: 0),
            .init(color: Color(hex: 0x9AAAE6), location: 0.42),
            .init(color: Color(hex: 0xD7A9D9), location: 0.74),
            .init(color: Color(hex: 0xF7C3AE), location: 1),
        ],
        startPoint: UnitPoint(x: 0.3, y: 0),
        endPoint: UnitPoint(x: 0.7, y: 1)
    )

    /// التصنيفات الأربعة بترتيب عرضها (الشرائح، و«تقدمك»)
    static let categories = ["خارجية", "فنون", "استرخاء", "رياضة"]

    /// لون كل تصنيف: نفسه في النقاط والشرائح وأعمدة «تقدمك»
    static func categoryColor(_ category: String) -> Color {
        switch category {
        case "خارجية": Color(.categoryOutdoor)
        case "فنون": Color(.categoryArts)
        case "استرخاء": Color(.categoryRelax)
        case "رياضة": Color(.categorySports)
        default: Color(.systemGray3)
        }
    }

    /// نظام ٤ نقاط، والهامش الجانبي ١٦ مثل iOS
    enum Spacing {
        /// ٤ نقاط: بين السطور المتلاصقة
        static let xs: CGFloat = 4
        /// ٨ نقاط: بين العناصر الصغيرة
        static let s: CGFloat = 8
        /// ١٢ نقطة: بين البطاقات في الشبكة
        static let m: CGFloat = 12
        /// ١٦ نقطة: الهامش الجانبي للصفحات
        static let l: CGFloat = 16
        /// ٢٤ نقطة: آخر الصفحة وبين الأقسام الكبيرة
        static let xl: CGFloat = 24
    }

    /// شبكة من عمودين (الأنشطة والمكتبة والمفضلة)
    static let twoColumns = [
        GridItem(.flexible(), spacing: Spacing.m),
        GridItem(.flexible(), spacing: Spacing.m),
    ]

    /// الزوايا: `card` للبطاقات والصور الكبيرة، و`small` للصور داخل البطاقات والحقول والبلاطات
    enum Radius {
        static let card: CGFloat = 22
        static let small: CGFloat = 14
    }
}

extension Color {
    /// لون من قيمة سداسية، للرسومات فقط (تارا، الشعلة، البرطمانات).
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

extension Animation {
    /// حركة واحدة لكل تغييرات الواجهة، ناعمة بدون ارتداد (مثل تطبيقات Apple)
    static let tara = Animation.smooth(duration: 0.3)
}

extension View {
    /// بطاقة بإطار رفيع وظل خفيف، لكل بطاقات الشبكات.
    func taraCard(cornerRadius: CGFloat = Theme.Radius.card) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return self
            .background(Color(.systemBackground), in: shape)
            .overlay { shape.strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5) }
            .shadow(color: .black.opacity(0.06), radius: 7, y: 4)
    }
}
