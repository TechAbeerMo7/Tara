// RootTabView.swift
// الشاشة الجذرية للتطبيق: شريط التبويبات الثلاثة، وكل النوافذ اللي تطلع فوقها
// (ورقة الاقتراح، وورقة التوثيق، و«كفو عليك!»، وتنبيه النشاط الجاري، والإشعار العلوي).

import SwiftUI

/// التبويبات الثلاثة، وفوقها كل اللي يطلع فوق التطبيق.
/// كل النوافذ هنا في مكان واحد، عشان أي شاشة تقدر تفتحها بتغيير قيمة في `AppRouter`.
struct RootTabView: View {
    /// التنقل والنوافذ المفتوحة
    @Environment(AppRouter.self) private var router
    /// الإشعارات العلوية
    @Environment(BannerCenter.self) private var banners
    /// يعرف إذا فيه تعارض (نشاط جارٍ) عشان يطلع التنبيه
    @Environment(ActivityStarter.self) private var starter
    /// عشان نعرض اسم النشاط الجاري داخل التنبيه
    @Environment(TaraStore.self) private var tara

    var body: some View {
        // @Bindable يخلينا نسوي ربط ($) مع خصائص الـ Store داخل الـ body
        @Bindable var router = router
        @Bindable var starter = starter

        // الواجهة من اليمين لليسار، فأول تبويب («اكتشف») يظهر على اليمين
        TabView(selection: $router.tab) {
            Tab("اكتشف", systemImage: "house", value: AppTab.discover) {
                DiscoverTab()
            }
            Tab("المكتبة", systemImage: "photo.on.rectangle.angled", value: AppTab.library) {
                LibraryView()
            }
            Tab("المفضلة", systemImage: "heart", value: AppTab.favorites) {
                FavoritesTab()
            }
        }
        // كل نافذة لما تتسكّر تنادي `runAfterDismiss`، عشان لو فيه خطوة جاية (مثل فتح نافذة ثانية)
        // تتنفذ بعد ما تخلص حركة الإغلاق، بدون تأخير بالوقت
        .sheet(isPresented: $router.showsPreferences, onDismiss: router.runAfterDismiss) {
            PreferencesSheet()
        }
        .sheet(isPresented: $router.showsDocumentation, onDismiss: router.runAfterDismiss) {
            DocumentSheet()
        }
        .fullScreenCover(isPresented: $router.showsCelebration, onDismiss: router.runAfterDismiss) {
            CelebrationView()
        }
        // يطلع التنبيه لما يكون `starter.conflict` فيه قيمة، ولما يتسكّر نمسحها
        .alert("عندك نشاط جارٍ الآن", isPresented: $starter.conflict.isPresent()) {
            // نفس تنبيه «تجاهل اللحظة؟»: الإلغاء بنفسجي يمين، والإنهاء أحمر يسار
            Button("إنهاء النشاط", role: .destructive) { starter.finishCurrent() }
            Button("إلغاء", role: .cancel) {}
        } message: {
            Text("أنهِ «\(tara.currentActivity?.name ?? "")» قبل تبدأ تجربة جديدة.")
        }
        // الإشعار العلوي فوق كل الشاشات والتبويبات
        .overlay(alignment: .top) {
            BannerOverlay()
        }
    }
}

/// الإشعار العلوي: ينزل من فوق لما يكون فيه إشعار، والضغط عليه يسكّره.
/// منفصل عن `RootTabView` عشان ظهور الإشعار ما يعيد رسم التبويبات كلها.
private struct BannerOverlay: View {
    @Environment(BannerCenter.self) private var banners

    var body: some View {
        ZStack {
            if let banner = banners.current {
                TopBannerView(banner: banner) { banners.performAction() }
                    .padding(.horizontal, 12)
                    .padding(.top, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onTapGesture { banners.dismiss() }
                    // معرّف لكل إشعار: لو طلع إشعار جديد مكان القديم، يتبدّل بحركة
                    .id(banner.id)
            }
        }
        .animation(.tara, value: banners.current?.id)
    }
}

extension Binding {
    /// يحوّل قيمة اختيارية لـ Bool، عشان نستخدمها مع `.alert(isPresented:)`:
    /// - يرجع `true` لو فيه قيمة.
    /// - لما يتسكّر التنبيه (يصير `false`) يمسح القيمة.
    func isPresent<Wrapped>() -> Binding<Bool> where Value == Wrapped? {
        Binding<Bool>(
            get: { wrappedValue != nil },
            set: { if !$0 { wrappedValue = nil } }
        )
    }
}
