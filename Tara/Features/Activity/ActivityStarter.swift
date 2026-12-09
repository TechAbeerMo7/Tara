// ActivityStarter.swift
// منطق بدء النشاط وطلب اقتراح جديد، والتنبيه لو فيه نشاط جارٍ. في مكان واحد عشان
// كل الأزرار («ابدأ»، «ابدأ النشاط»، «اقترح لي نشاطًا») تتصرف بنفس الطريقة.

import SwiftUI

/// منطق بدء النشاط و«اقترح لي نشاطًا» في مكان واحد:
/// - لو فيه نشاط جارٍ: تنبيه «عندك نشاط جارٍ الآن».
/// - غير كذا: يبدأ النشاط ويرجع للرئيسية، أو يفتح ورقة الاقتراح.
@MainActor
@Observable
final class ActivityStarter {
    /// ليش طلع التنبيه: بدء نشاط ثاني، أو طلب اقتراح جديد
    enum Conflict: Equatable {
        case start(Activity.ID)
        case suggest
    }

    /// حالة المستخدم (النشاط الحالي)
    private let tara: TaraStore
    /// للتنقل للرئيسية وفتح النوافذ
    private let router: AppRouter
    /// لإشعار «بدأت ...، استمتع!»
    private let banners: BannerCenter

    /// لو فيه قيمة، يطلع تنبيه «عندك نشاط جارٍ الآن» (في `RootTabView`)
    var conflict: Conflict?

    init(tara: TaraStore, router: AppRouter, banners: BannerCenter) {
        self.tara = tara
        self.router = router
        self.banners = banners
    }

    /// للمعاينات
    convenience init() {
        self.init(tara: TaraStore(defaults: UserDefaults(suiteName: "preview") ?? .standard),
                  router: AppRouter(), banners: BannerCenter())
    }

    /// «ابدأ»: يبدأ النشاط ويرجع للرئيسية ويطلع إشعار.
    /// لو نفس النشاط جارٍ يرجع للرئيسية بس، ولو نشاط ثاني جارٍ يطلع التنبيه.
    func start(_ id: Activity.ID) {
        if case .ongoing(let current) = tara.status {
            if current == id { router.goHome() } else { conflict = .start(id) }
            return
        }
        guard let activity = Activity.find(id) else { return }
        tara.start(id)
        router.goHome()
        router.favoritesPath.removeAll()
        banners.show(.started(activity.name))
    }

    /// القلب: يضيف النشاط للمفضلة أو يشيله، ويطلع الإشعار المناسب.
    /// حطيناها هنا عشان القلب في البطاقة وفي التفاصيل يتصرفون نفس الشي.
    func toggleFavorite(_ id: Activity.ID) {
        banners.show(tara.toggleFavorite(id) ? .favoriteAdded : .favoriteRemoved)
    }

    /// «اقترح لي نشاطًا»: يفتح ورقة الاقتراح، أو التنبيه لو فيه نشاط جارٍ.
    func suggest() {
        if case .ongoing = tara.status {
            conflict = .suggest
        } else {
            router.showsPreferences = true
        }
    }

    /// «إنهاء النشاط» من التنبيه: يرجع للرئيسية ويفتح «كفو عليك!».
    func finishCurrent() {
        let beforeSuggest = conflict == .suggest
        conflict = nil
        router.goHome()
        tara.finish()
        router.celebrate(beforeSuggest: beforeSuggest)
    }
}
