// TaraStore.swift
// حالة المستخدم كلها ما عدا الذكريات: المفضلة، والنشاط الحالي، والسلسلة (الأيام المتتالية)،
// والأنشطة المنجزة («تقدمك»)، واختيارات البحث، وحالة الإنترنت. تنحفظ في UserDefaults.

import SwiftUI
import Network

/// حالة النشاط الحالي في الرئيسية.
enum ActivityStatus: Equatable {
    /// ما فيه نشاط
    case none
    /// المستخدم بدأ نشاط وللحين ما أنهاه («جارٍ الآن»)
    case ongoing(Activity.ID)
    /// أنهاه وللحين ما وثّقه («تم الانتهاء»)
    case done(Activity.ID)

    /// معرّف النشاط لو فيه نشاط
    var activityID: Activity.ID? {
        switch self {
        case .none: nil
        case .ongoing(let id), .done(let id): id
        }
    }
}

/// اختيارات «اقترح لي نشاطًا».
struct Preferences: Equatable, Codable {
    /// الطاقة اللي يحس فيها المستخدم الحين
    var energy: Energy = .mid
    /// أعلى سعر للشخص بالريال، و٣٠٠ تعني «٣٠٠ أو أكثر»
    var budget: Double = 150
    /// عدد الأشخاص، و٣ تعني «٣ أو أكثر»
    var people: Int = 2
}

/// شكل بيانات المستخدم كما تنحفظ في UserDefaults (بيانات صغيرة، والذكريات في SwiftData).
/// الأسماء ثابتة عشان البيانات المحفوظة من النسخ القديمة تنقرا.
private struct TaraSnapshot: Codable {
    var favorites: [String]
    /// "none" أو "ongoing" أو "done"
    var statusKind: String
    var activityID: String?
    var streak: Int
    var lastCompletionDate: Date?
    var energy: String
    var budget: Double
    var people: Int
    /// أضيفت لاحقًا، فتكون اختيارية للبيانات القديمة
    var completed: [String]?
}

/// حالة المستخدم. تنحفظ في الجهاز بعد كل تغيير.
/// `@Observable` تخلي الشاشات تتحدّث لحالها لما تتغيّر أي قيمة تقراها.
/// `@MainActor` لأن الشاشات تقراها من الخيط الرئيسي.
@MainActor
@Observable
final class TaraStore {
    /// معرّفات الأنشطة المفضلة بترتيب إضافتها
    private(set) var favorites: [Activity.ID] = [] { didSet { save() } }
    /// النشاط الحالي (جارٍ أو تم)
    private(set) var status: ActivityStatus = .none { didSet { save() } }
    /// عدد الأيام المتتالية اللي خلّص فيها المستخدم نشاط (مو عدد الأنشطة)
    private(set) var streak = 0 { didSet { save() } }
    /// الأنشطة اللي خلّصها المستخدم ولو مرة (لـ«تقدمك»)
    private(set) var completed: Set<Activity.ID> = [] { didSet { save() } }
    /// اختيارات «اقترح لي نشاطًا» (تنحفظ عشان ترجع نفسها المرة الجاية)
    var preferences = Preferences() { didSet { save() } }

    /// هل خلّص المستخدم نشاط اليوم؟ (تنحسب من `lastCompletionDate`، ما تنحفظ)
    private(set) var doneToday = false
    /// هل الجوال متصل بالإنترنت؟ (لصفحة «بدون اتصال» في «أنشطة لك»)
    private(set) var isOnline = true

    /// تاريخ آخر يوم خلّص فيه المستخدم نشاط، عشان نعرف إذا السلسلة مستمرة
    private var lastCompletionDate: Date? { didSet { save() } }

    /// مكان الحفظ (في المعاينات نمرر مكان منفصل عشان ما نخرب بيانات التطبيق)
    private let defaults: UserDefaults
    /// مفتاح البيانات في UserDefaults
    private static let key = "tara.user-state.v1"
    /// يراقب اتصال الإنترنت
    private let monitor = NWPathMonitor()
    /// `true` وقت قراءة البيانات المحفوظة، عشان `didSet` ما يحفظ وهو يقرا
    private var isLoading = true

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
        isLoading = false
        refreshStreak()
        // NWPathMonitor ينادي من خيط ثاني، فنرجع للخيط الرئيسي قبل ما نغيّر القيمة
        monitor.pathUpdateHandler = { [weak self] path in
            let online = path.status == .satisfied
            Task { @MainActor [weak self] in self?.isOnline = online }
        }
        monitor.start(queue: DispatchQueue(label: "tara.network"))
    }

    // MARK: الحفظ

    /// يقرا البيانات المحفوظة. أي نشاط محذوف من التطبيق ينشال من المفضلة والتقدم.
    private func load() {
        guard let data = defaults.data(forKey: Self.key),
              let snapshot = try? JSONDecoder().decode(TaraSnapshot.self, from: data) else { return }
        favorites = snapshot.favorites.filter { Activity.find($0) != nil }
        streak = max(0, snapshot.streak)
        lastCompletionDate = snapshot.lastCompletionDate
        completed = Set((snapshot.completed ?? []).filter { Activity.find($0) != nil })
        preferences = Preferences(energy: Energy(rawValue: snapshot.energy) ?? .mid,
                                  budget: snapshot.budget, people: snapshot.people)
        if let id = snapshot.activityID, Activity.find(id) != nil {
            switch snapshot.statusKind {
            case "ongoing": status = .ongoing(id)
            case "done": status = .done(id)
            default: status = .none
            }
        }
    }

    /// يحفظ كل البيانات. ينادى تلقائيًا من `didSet` لأي قيمة تتغيّر.
    private func save() {
        guard !isLoading else { return }
        let kind = switch status {
        case .none: "none"
        case .ongoing: "ongoing"
        case .done: "done"
        }
        let snapshot = TaraSnapshot(favorites: favorites, statusKind: kind, activityID: status.activityID,
                                    streak: streak, lastCompletionDate: lastCompletionDate,
                                    energy: preferences.energy.rawValue, budget: preferences.budget,
                                    people: preferences.people, completed: completed.sorted())
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: Self.key)
        }
    }

    // MARK: السلسلة

    /// مستخدم ما خلّص ولا نشاط للحين (عشان نعرض «ابدأ سلسلتك اليوم»)
    var isNewUser: Bool { lastCompletionDate == nil }

    /// يتأكد إن السلسلة صحيحة لليوم. تنادى عند فتح التطبيق، والرجوع له، ومنتصف الليل.
    /// السلسلة تبقى لو آخر إنجاز اليوم أو أمس، وتنقطع (تصير ٠) لو فات يوم كامل بدون إنجاز.
    /// - Parameter now: الوقت الحالي (نقدر نمرر وقت ثاني للتجربة)
    func refreshStreak(now: Date = .now) {
        guard let lastCompletionDate else {
            doneToday = false
            streak = 0
            return
        }
        let days = Calendar.current.daysBetween(lastCompletionDate, now)
        doneToday = days == 0
        if days > 1 { streak = 0 }
    }

    // MARK: المفضلة

    /// هل النشاط في المفضلة؟
    func isFavorite(_ id: Activity.ID) -> Bool { favorites.contains(id) }

    /// الأنشطة المفضلة نفسها (بترتيب الأنشطة في التطبيق)
    var favoriteActivities: [Activity] {
        Activity.catalog.filter { favorites.contains($0.id) }
    }

    /// يضيف النشاط للمفضلة لو مو موجود، ويشيله لو موجود.
    /// - Returns: `true` لو انضاف، و`false` لو انشال (عشان نختار الإشعار المناسب).
    @discardableResult
    func toggleFavorite(_ id: Activity.ID) -> Bool {
        if let i = favorites.firstIndex(of: id) {
            favorites.remove(at: i)
            return false
        }
        favorites.append(id)
        return true
    }

    // MARK: الاقتراحات

    /// الأنشطة اللي تناسب اختيارات المستخدم في «اقترح لي نشاطًا» (الميزانية، والأشخاص، والطاقة).
    var suggestions: [Activity] {
        Activity.catalog.filter { activity in
            // «+٣٠٠» يعني بدون حد أعلى
            let fitsBudget = preferences.budget >= 300 || Double(activity.price) <= preferences.budget
            // «٣+» يعني أي نشاط يناسب ٣ أشخاص أو أكثر
            let fitsPeople = preferences.people >= 3
                ? activity.people.upperBound >= 3
                : activity.people.contains(preferences.people)
            // طاقة عالية: كل الأنشطة. متوسطة: إلا العالية. منخفضة: المنخفضة بس.
            let fitsEnergy = switch preferences.energy {
            case .high: true
            case .mid: activity.energy != .high
            case .low: activity.energy == .low
            }
            return fitsBudget && fitsPeople && fitsEnergy
        }
    }

    // MARK: التقدم

    /// نسبة الأنشطة اللي جرّبها المستخدم في التصنيف (من ٠ إلى ١).
    /// مثلًا خلّص ٢ من ٤ أنشطة «فنون» = ٠٫٥ (٥٠٪).
    func progress(in category: String) -> Double {
        let total = Activity.count(in: category)
        guard total > 0 else { return 0 }
        let done = completed.count { Activity.find($0)?.category == category }
        return Double(done) / Double(total)
    }

    /// يضيف أنشطة للمنجزة (للذكريات المنقولة من النسخة القديمة).
    func markCompleted(_ ids: [Activity.ID]) {
        completed.formUnion(ids.filter { Activity.find($0) != nil })
    }

    // MARK: النشاط الحالي

    /// النشاط الحالي نفسه (جارٍ أو تم)، أو `nil`
    var currentActivity: Activity? { Activity.find(status.activityID) }

    /// يبدأ نشاط. (التأكد إن ما فيه نشاط ثاني جارٍ يصير في `ActivityStarter`)
    func start(_ id: Activity.ID) {
        status = .ongoing(id)
    }

    /// يُنهي النشاط الجاري ويحدّث السلسلة والتقدم.
    /// تنحسب شعلة وحدة بس لكل يوم، حتى لو خلّص المستخدم أكثر من نشاط.
    func finish(now: Date = .now) {
        guard case .ongoing(let id) = status else { return }
        refreshStreak(now: now)
        if !doneToday {
            // لو آخر إنجاز كان أمس تكمل السلسلة، وإلا تبدأ من جديد بيوم واحد
            let continues = lastCompletionDate.map { Calendar.current.daysBetween($0, now) == 1 } ?? false
            streak = continues ? streak + 1 : 1
            lastCompletionDate = now
            doneToday = true
        }
        completed.insert(id)
        status = .done(id)
    }

    /// يمسح النشاط الحالي (بعد التوثيق، أو لو اختار «لا أريد التوثيق»).
    func clearActivity() {
        status = .none
    }
}

extension Calendar {
    /// عدد الأيام بين تاريخين حسب التقويم، مو حسب ٢٤ ساعة.
    /// مثلًا ١١ بالليل و١ الصبح اللي بعده = يوم واحد.
    func daysBetween(_ from: Date, _ to: Date) -> Int {
        dateComponents([.day], from: startOfDay(for: from), to: startOfDay(for: to)).day ?? 0
    }
}

/// نصوص مشتركة بين أكثر من شاشة.
enum TaraText {
    /// عدد أيام السلسلة بالصيغة العربية الصحيحة: «يوم واحد»، «يومين متتاليين»، «٣ أيام متتالية»، «١١ يومًا متتاليًا».
    static func streakDays(_ n: Int) -> String {
        switch n {
        case 1: String(localized: "يوم واحد")
        case 2: String(localized: "يومين متتاليين")
        case 3...10: "\(n.arabic) أيام متتالية"
        default: "\(n.arabic) يومًا متتاليًا"
        }
    }
}
