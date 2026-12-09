// AppRouter.swift
// كل التنقل في التطبيق في مكان واحد: التبويب المختار، والصفحات المفتوحة في كل تبويب،
// والنوافذ (الأوراق و«كفو عليك!»). الشاشات ما تتنقل بنفسها، بس تغيّر قيم هنا.

import SwiftUI

/// التبويبات الثلاثة. الواجهة من اليمين لليسار، فأول تبويب («اكتشف») يظهر على اليمين.
enum AppTab: Hashable {
    case library, discover, favorites
}

/// الصفحات اللي ممكن تنفتح داخل تبويبي «اكتشف» و«المفضلة».
enum DiscoverRoute: Hashable {
    /// «أنشطة لك» (نتائج البحث)
    case results
    /// «تفاصيل النشاط» لنشاط معيّن
    case activity(Activity.ID)
}

/// يتحكم بالتنقل والنوافذ. لو نافذة لازم تفتح بعد ما تتسكّر ثانية، نخزّن الخطوة الجاية
/// وننفذها في `onDismiss` (بدل التأخير بالوقت)، فتكون الحركة نفس تطبيقات Apple.
@MainActor
@Observable
final class AppRouter {
    /// التبويب المختار حاليًا
    var tab: AppTab = .discover
    /// الصفحات المفتوحة فوق الرئيسية في «اكتشف» (فاضي = الرئيسية)
    var discoverPath: [DiscoverRoute] = []
    /// الصفحات المفتوحة فوق «المفضلة»
    var favoritesPath: [DiscoverRoute] = []
    /// تنقل تبويب المكتبة (له Router خاص لأنه يحفظ الذكرى المعروضة)
    let library = LibraryRouter()

    /// ورقة «اقترح لي نشاطًا»
    var showsPreferences = false
    /// شاشة «كفو عليك!»
    var showsCelebration = false
    /// ورقة «وثّق لحظتك»
    var showsDocumentation = false
    /// «كفو عليك!» جات من «اقترح لي نشاطًا»: بدل «لاحقًا» يطلع «لا أريد التوثيق»
    var celebrationBeforeSuggest = false
    /// يتغيّر مع كل بحث، و«أنشطة لك» تعرض «تارا تدوّر» لكل بحث جديد
    private(set) var searchID = UUID()

    /// الخطوة اللي تتنفذ بعد ما تتسكّر النافذة الحالية.
    /// `@ObservationIgnored` لأن تغييرها ما يحتاج يعيد رسم أي شاشة.
    @ObservationIgnored private var afterDismiss: (@MainActor () -> Void)?

    /// يرجع لتبويب «اكتشف» ويسكّر كل الصفحات فوق الرئيسية.
    func goHome() {
        tab = .discover
        discoverPath.removeAll()
    }

    /// «اعرض الأنشطة»: تتسكّر ورقة الاقتراح، وبعدها تنفتح «أنشطة لك».
    func searchActivities() {
        searchID = UUID()
        afterDismiss = { [weak self] in
            guard let self else { return }
            tab = .discover
            // لو «أنشطة لك» مفتوحة أصلًا ما نفتحها مرة ثانية فوق نفسها
            if discoverPath.last != .results { discoverPath = [.results] }
        }
        showsPreferences = false
    }

    /// «إعادة المحاولة» داخل «أنشطة لك»: بحث جديد بدون ما نعيد فتح الصفحة.
    func retrySearch() {
        searchID = UUID()
    }

    /// يفتح «كفو عليك!».
    /// - Parameter beforeSuggest: `true` لو المستخدم كان يبي اقتراح جديد وأنهى نشاطه الجاري.
    func celebrate(beforeSuggest: Bool) {
        celebrationBeforeSuggest = beforeSuggest
        showsCelebration = true
    }

    /// يسكّر «كفو عليك!»، وبعد ما تتسكّر ينفذ الخطوة الجاية (مثل فتح التوثيق).
    func closeCelebration(then next: (@MainActor () -> Void)? = nil) {
        afterDismiss = next
        showsCelebration = false
    }

    /// تنادى من `onDismiss` لكل نافذة: تنفذ الخطوة المخزّنة (لو فيه) وتمسحها.
    func runAfterDismiss() {
        let next = afterDismiss
        afterDismiss = nil
        next?()
    }
}
