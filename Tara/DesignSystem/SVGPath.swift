// SVGPath.swift
// سوينا هذي الأداة عشان نحوّل مسارات SVG من تصميمنا لـ `Path` في SwiftUI، ونرسم فيها تارا
// والبرطمانات والشعلة والشعار بنفس أشكال التصميم بالضبط.

import SwiftUI

extension Path {
    /// يبني `Path` من نص مسار SVG (الأوامر المطلقة M و L و H و V و Q و C و Z).
    /// نستخدمه عشان ننقل رسومات تارا من تصميمنا كما هي بدون ما نعيد رسمها نقطة نقطة.
    init(svg: String) {
        self.init()

        // نفصل الأوامر عن الأرقام
        var tokens: [String] = []
        var current = ""
        for ch in svg {
            if "MLHVQCZ".contains(ch) {
                if !current.isEmpty { tokens.append(current); current = "" }
                tokens.append(String(ch))
            } else if ch == " " || ch == "," || ch == "\n" {
                if !current.isEmpty { tokens.append(current); current = "" }
            } else if ch == "-" && !current.isEmpty {
                tokens.append(current)
                current = "-"
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { tokens.append(current) }

        /// مكاننا الحالي في قائمة الأوامر والأرقام
        var i = 0
        /// آخر أمر (SVG يسمح تتكرر الأرقام بدون ما يتكرر الأمر)
        var command = ""
        /// آخر نقطة وصلنا لها (يحتاجها H و V)
        var last = CGPoint.zero

        /// يقرا الرقم الجاي
        func number() -> CGFloat {
            defer { i += 1 }
            return i < tokens.count ? CGFloat(Double(tokens[i]) ?? 0) : 0
        }
        /// يقرا رقمين (x و y) كنقطة
        func point() -> CGPoint {
            let x = number()
            return CGPoint(x: x, y: number())
        }

        while i < tokens.count {
            if Double(tokens[i]) == nil {
                command = tokens[i]
                i += 1
                if command == "Z" {
                    closeSubpath()
                    continue
                }
            }
            switch command {
            case "M":
                last = point()
                move(to: last)
                // الأرقام اللي بعد M بدون أمر جديد تنقرا كخطوط (L) حسب معيار SVG
                command = "L"
            case "L":
                last = point()
                addLine(to: last)
            case "H":
                last = CGPoint(x: number(), y: last.y)
                addLine(to: last)
            case "V":
                last = CGPoint(x: last.x, y: number())
                addLine(to: last)
            case "Q":
                let control = point()
                last = point()
                addQuadCurve(to: last, control: control)
            case "C":
                let c1 = point()
                let c2 = point()
                last = point()
                addCurve(to: last, control1: c1, control2: c2)
            default:
                i += 1 // أمر غير مدعوم: نتجاهله
            }
        }
    }

    /// مضلّع من نقاط (نستخدمه للنجوم الصغيرة داخل البرطمان).
    init(polygon points: [CGPoint]) {
        self.init()
        guard let first = points.first else { return }
        move(to: first)
        for p in points.dropFirst() { addLine(to: p) }
        closeSubpath()
    }
}
