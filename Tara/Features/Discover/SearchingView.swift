// SearchingView.swift
// حالة «تارا تدوّر على نشاط» اللي تطلع ثانية ونص قبل نتائج «أنشطة لك».

import SwiftUI

/// «تارا تدوّر على نشاط»: داخل صفحة «أنشطة لك» قبل ما تطلع النتائج.
/// تارا تلتفت يمين ويسار كأنها تدوّر، وتحتها ثلاث نقاط تحميل.
struct SearchingView: View {
    var body: some View {
        VStack(spacing: 0) {
            LookingAroundTara()
                .frame(width: 124, height: 124)

            Text("تارا تدوّر على نشاط")
                .font(.title3.bold())
                .padding(.top, 20)

            Text("تبحث لك عن تجربة تناسب اختياراتك")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.top, 6)

            LoadingDots()
                .padding(.top, 22)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }
}

/// تارا تطالع يمين ويسار بعيونها كل ٢٫٤ ثانية، والجسم ثابت.
struct LookingAroundTara: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let p = reduceMotion ? 0 : motionPhase(timeline.date.timeIntervalSinceReferenceDate, period: 2.4)
            // موجة مسطّحة من فوق وتحت: تثبت النظرة شوي بكل جهة
            let wave = sin(p * 2 * .pi)
            let look = CGFloat(max(-1, min(1, wave * 1.6)))

            TaraView(face: .happy, look: look)
        }
        // «يمين ويسار» حقيقيين، ما ننعكس مع الاتجاه العربي
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

#Preview {
    SearchingView()
}
