// RiyalSign.swift
// رمز الريال السعودي مرسوم كشكل (Shape)، و`PriceView` اللي يعرض السعر أو «مجاني».

import SwiftUI

/// رمز الريال السعودي الرسمي (اعتمده البنك المركزي السعودي، Unicode U+20C1).
/// خطوط الجوال للحين ما فيها الرمز، فنرسمه بنفسنا من شكله الرسمي.
/// الشكل مأخوذ من «Saudi Riyal Font» لعمران الحداد (رخصة SIL Open Font License 1.1).
struct RiyalSign: Shape {
    /// شكل الرمز (من ملف الخط) بإحداثياته الأصلية
    private static let glyph = Path(svg: "M750,1119 C730,1163,716,1211,711,1262 C711,1262,1136,1172,1136,1172 C1156,1127,1169,1079,1174,1028 C1174,1028,750,1119,750,1119Z M1136,901 C1136,901,1136,901,1136,901 C1156,857,1169,809,1174,758 C1174,758,843,828,843,828 C843,828,843,693,843,693 C843,693,1136,631,1136,631 C1156,587,1169,538,1174,488 C1174,488,843,558,843,558 C843,558,843,72,843,72 C793,100,748,138,711,183 C711,183,711,586,711,586 C711,586,579,614,579,614 C579,614,579,6,579,6 C528,34,483,72,447,117 C447,117,447,642,447,642 C447,642,151,705,151,705 C131,750,117,798,112,849 C112,849,447,777,447,777 C447,777,447,948,447,948 C447,948,88,1024,88,1024 C68,1068,55,1117,50,1167 C50,1167,425,1088,425,1088 C456,1081,482,1063,499,1038 C499,1038,568,936,568,936 C568,936,568,936,568,936 C575,926,579,913,579,899 C579,899,579,749,579,749 C579,749,711,721,711,721 C711,721,711,992,711,992 C711,992,1136,901,1136,901Z")
    /// حدود الرمز داخل مساحة الرسم (١٢٥٦ × ١٢٥٦)
    private static let bounds = CGRect(x: 50, y: 6, width: 1124, height: 1256)

    /// يكبّر الرمز ويوسّطه داخل المساحة المعطاة بدون ما يتمطط.
    func path(in rect: CGRect) -> Path {
        let b = Self.bounds
        let s = min(rect.width / b.width, rect.height / b.height)
        let dx = rect.midX - b.midX * s
        let dy = rect.midY - b.midY * s
        return Self.glyph.applying(CGAffineTransform(a: s, b: 0, c: 0, d: s, tx: dx, ty: dy))
    }
}

/// السعر: الرقم بالأرقام العربية ورمز الريال على يساره (حسب إرشادات البنك المركزي للعربي)،
/// أو «مجاني» لو صفر. الرمز يكبر ويصغر مع حجم الخط.
struct PriceView: View {
    /// السعر بالريال، و٠ يعرض «مجاني»
    let price: Int
    /// «٣٠٠+» للحد الأعلى في شريط الميزانية
    var orMore = false

    /// حجم الرمز. `@ScaledMetric` يكبّره مع حجم الخط اللي يختاره المستخدم في الإعدادات
    @ScaledMetric(relativeTo: .body) private var signSize: CGFloat = 13

    var body: some View {
        if price == 0 {
            Text("مجاني")
        } else {
            HStack(spacing: 3) {
                // في سطر عربي «٣٠٠+» تنقرأ وتنعرض «+٣٠٠»
                Text(verbatim: orMore ? "\(price.arabic)+" : price.arabic)
                RiyalSign()
                    .frame(width: signSize * 0.9, height: signSize)
                    .accessibilityHidden(true)
            }
            .fixedSize()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(orMore ? "\(price.arabic) ريال أو أكثر" : "\(price.arabic) ريال"))
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 12) {
        PriceView(price: 0)
        PriceView(price: 45).font(.footnote)
        PriceView(price: 150).font(.title.bold())
        PriceView(price: 300, orMore: true).font(.caption)
    }
    .padding()
    .environment(\.layoutDirection, .rightToLeft)
}
