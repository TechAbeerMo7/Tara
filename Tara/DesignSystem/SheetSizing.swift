// SheetSizing.swift
// أدوات تخلي الورقة (sheet) تاخذ قد محتواها بالضبط، بدل الارتفاع الثابت (نص أو كامل الشاشة).

import SwiftUI

extension View {
    /// يقيس ارتفاع المحتوى ويحفظه، عشان الورقة تاخذ قد محتواها بالضبط بدون مساحة بيضاء زايدة.
    func measureHeight(_ height: Binding<CGFloat>) -> some View {
        onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { newValue in
            height.wrappedValue = newValue
        }
    }

    /// ارتفاع الورقة = المحتوى + الشريط العلوي (+ أي زر ثابت تحت).
    /// لو المحتوى أطول من الشاشة، النظام يوقفها عند أكبر ارتفاع ويصير المحتوى يتمرر.
    func fittedSheet(contentHeight: CGFloat, extra: CGFloat = 0) -> some View {
        // ارتفاع الشريط العلوي للورقة (العنوان وزر الإغلاق)
        let navigationBar: CGFloat = 64
        return presentationDetents(contentHeight > 0
                                   ? [.height(contentHeight + navigationBar + extra)]
                                   : [.medium])
    }
}
