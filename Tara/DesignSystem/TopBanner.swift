// TopBanner.swift
// الإشعار العلوي (مثل «تم حفظ الذكرى»): شكل الإشعار، وكل الإشعارات الجاهزة،
// و`BannerCenter` اللي يعرضه ويخفيه تلقائيًا. iOS ما فيه مكوّن جاهز لهذا، فبنيناه.

import SwiftUI

/// إشعار علوي قصير مثل إشعارات iOS، وممكن يكون فيه زر (مثل «عرض» أو «تراجع»).
struct Banner: Identifiable, Equatable {
    /// معرّف جديد لكل إشعار، عشان لو طلع نفس الإشعار مرتين تتبدّل الحركة
    let id = UUID()
    /// السطر الأول (عريض)
    var title: String
    /// سطر ثاني اختياري
    var message: String? = nil
    /// اسم رمز SF Symbols داخل الدائرة
    var systemImage: String
    /// لون الدائرة (أخضر نجاح، أحمر حذف...)
    var tint: Color
    /// نص زر اختياري (مثل «إعادة»)
    var actionTitle: String? = nil
    /// وش يسوي الزر
    var action: (@MainActor () -> Void)? = nil

    /// إشعارين متساويين لو نفس المعرّف (الدوال ما تنقارن، فنقارن المعرّف بس)
    static func == (lhs: Banner, rhs: Banner) -> Bool { lhs.id == rhs.id }

    // MARK: المكتبة

    static var deleted: Banner {
        Banner(title: String(localized: "تم الحذف"), message: String(localized: "انحذفت الذكرى من مكتبتك"),
               systemImage: "trash.fill", tint: Theme.danger)
    }

    static var downloaded: Banner {
        Banner(title: String(localized: "نُزّلت الصورة"), message: String(localized: "تجدها في تطبيق الصور"),
               systemImage: "arrow.down", tint: Theme.success)
    }

    static var downloadFailed: Banner {
        Banner(title: String(localized: "تعذّر تنزيل الصورة"), message: String(localized: "اسمح لتارا بإضافة الصور من الإعدادات"),
               systemImage: "exclamationmark", tint: Theme.warning)
    }

    // MARK: الأنشطة والتوثيق

    static func started(_ name: String) -> Banner {
        Banner(title: "بدأت «\(name)»، استمتع!", systemImage: "play.fill", tint: Theme.info)
    }

    static var saved: Banner {
        Banner(title: String(localized: "تم حفظ الذكرى في مكتبتك"), systemImage: "checkmark", tint: Theme.success)
    }

    static func saveFailed(retry: @escaping @MainActor () -> Void) -> Banner {
        Banner(title: String(localized: "ما قدرنا نحفظ الذكرى، جرّب مرة ثانية"), systemImage: "exclamationmark",
               tint: Theme.danger, actionTitle: String(localized: "إعادة"), action: retry)
    }

    static var captionUpdated: Banner {
        Banner(title: String(localized: "تم تحديث الوصف"), systemImage: "checkmark", tint: Theme.success)
    }

    // MARK: المفضلة

    static var favoriteAdded: Banner {
        Banner(title: String(localized: "أُضيفت للمفضلة"), systemImage: "heart.fill", tint: Theme.heart)
    }

    static var favoriteRemoved: Banner {
        Banner(title: String(localized: "أُزيلت من المفضلة"), systemImage: "heart.slash.fill", tint: Theme.warning)
    }
}

/// مسؤول عن عرض الإشعار وإخفائه تلقائيًا.
@MainActor
@Observable
final class BannerCenter {
    /// الإشعار الظاهر الحين (أو `nil`)
    private(set) var current: Banner?
    /// مهمة الإخفاء التلقائي، نلغيها لو طلع إشعار جديد قبل ما يختفي القديم
    private var hideTask: Task<Void, Never>?

    /// يعرض إشعار، ويخفيه بعد ثواني.
    func show(_ banner: Banner) {
        hideTask?.cancel()
        current = banner
        // يقرأ VoiceOver الإشعار للمستخدم
        AccessibilityNotification.Announcement(banner.title).post()
        // الإشعار اللي فيه زر يبقى وقت أطول عشان يلحق المستخدم يضغطه
        let seconds = banner.actionTitle == nil ? 2.6 : 4.0
        hideTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            self?.current = nil
        }
    }

    /// يخفي الإشعار الحين (لما يضغط عليه المستخدم).
    func dismiss() {
        hideTask?.cancel()
        current = nil
    }

    /// يسكّر الإشعار وينفذ زره.
    func performAction() {
        let action = current?.action
        dismiss()
        action?()
    }
}

/// شكل الإشعار: دائرة ملوّنة فيها رمز، والنص، وزر اختياري، فوق خلفية زجاجية.
struct TopBannerView: View {
    /// الإشعار اللي نعرضه
    let banner: Banner
    /// ينادى لما يضغط المستخدم زر الإشعار
    var onAction: () -> Void = {}

    var body: some View {
        HStack(spacing: Theme.Spacing.m) {
            Image(systemName: banner.systemImage)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(banner.tint, in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(banner.title)
                    .font(.subheadline.weight(.bold))
                if let message = banner.message {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)

            if let actionTitle = banner.actionTitle {
                Button(actionTitle, action: onAction)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 30)
                    .background(Theme.secondaryFill, in: .capsule)
                    .buttonStyle(.plain)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, Theme.Spacing.m)
        .background(.regularMaterial, in: .rect(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 17, y: 12)
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    VStack(spacing: 16) {
        TopBannerView(banner: .deleted)
        TopBannerView(banner: .saved)
        TopBannerView(banner: .started("زيارة برج المملكة"))
    }
    .padding()
    .environment(\.layoutDirection, .rightToLeft)
}
