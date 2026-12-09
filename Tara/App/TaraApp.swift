// TaraApp.swift
// نقطة بداية التطبيق: ينشئ كل مصادر البيانات (Stores) مرة وحدة، ويفتح قاعدة بيانات الذكريات،
// ويعرض شاشة البداية فوق التبويبات، ويوزّع البيانات على كل الشاشات عن طريق `environment`.

import SwiftUI
import SwiftData

/// التطبيق نفسه. `@main` تعني إن تشغيل التطبيق يبدأ من هنا.
/// التطبيق عربي بالكامل: لغة المشروع الوحيدة هي العربي، فكل الواجهة (حتى التنبيهات
/// وأشرطة النظام) تكون من اليمين لليسار تلقائيًا بدون أي كود إضافي.
@main
struct TaraApp: App {
    /// حالة المستخدم: المفضلة، والنشاط الحالي، والسلسلة، والتقدم، واختيارات البحث
    @State private var tara: TaraStore
    /// الإشعارات العلوية (مثل «تم حفظ الذكرى»)
    @State private var banners: BannerCenter
    /// التنقل: التبويب المختار، والصفحات المفتوحة، والأوراق
    @State private var router: AppRouter
    /// منطق بدء النشاط وتنبيه «عندك نشاط جارٍ الآن»
    @State private var starter: ActivityStarter
    /// هل شاشة البداية (الشعار المتحرك) لسا ظاهرة؟
    @State private var showsSplash = true
    /// حالة التطبيق: ظاهر قدام المستخدم، أو بالخلفية
    @Environment(\.scenePhase) private var scenePhase

    /// قاعدة بيانات SwiftData اللي فيها الذكريات (محفوظة في الجهاز)
    private let container: ModelContainer

    /// ينشئ كل الـ Stores ويربطها ببعض، ويفتح قاعدة البيانات، وينقل ذكريات النسخة القديمة لو موجودة.
    init() {
        let tara = TaraStore()
        let banners = BannerCenter()
        let router = AppRouter()
        _tara = State(initialValue: tara)
        _banners = State(initialValue: banners)
        _router = State(initialValue: router)
        // ActivityStarter يحتاج الثلاثة عشان يبدأ النشاط ويتنقل ويطلع إشعار
        _starter = State(initialValue: ActivityStarter(tara: tara, router: router, banners: banners))

        do {
            container = try ModelContainer(for: MemoryEntry.self)
        } catch {
            // لو ما انفتحت قاعدة البيانات ما يقدر التطبيق يشتغل، فنوقفه برسالة واضحة
            fatalError("Tara: could not open the memories store: \(error)")
        }
        // الذكريات المنقولة من النسخة القديمة تنحسب ضمن «تقدمك»
        tara.markCompleted(LegacyMemoryImport.run(into: container.mainContext))
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                RootTabView()

                // شاشة البداية فوق كل شي، وتختفي بتلاشي لما تخلص حركتها
                if showsSplash {
                    TaraSplashView {
                        withAnimation(.tara) { showsSplash = false }
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
            // نوزّع الـ Stores على كل الشاشات، وأي شاشة تقدر تقراها بـ @Environment
            .environment(tara)
            .environment(banners)
            .environment(router)
            .environment(starter)
            // أرقام عربية (١٢٣) وتقويم ميلادي في كل التطبيق
            .environment(\.locale, .tara)
            // لون التمييز (البنفسجي) للأزرار والروابط والتنبيهات
            .tint(Theme.accent)
            // لما يرجع المستخدم للتطبيق نتأكد إن السلسلة ما انقطعت
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { tara.refreshStreak() }
            }
            // لو كان التطبيق مفتوح وقت منتصف الليل، نحدّث السلسلة لليوم الجديد
            .task {
                for await _ in NotificationCenter.default.notifications(named: .NSCalendarDayChanged) {
                    tara.refreshStreak()
                }
            }
        }
        // يخلي قاعدة البيانات متاحة لـ @Query و modelContext في كل الشاشات
        .modelContainer(container)
    }
}
