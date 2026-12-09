// ResultsView.swift
// صفحة «أنشطة لك» (نتائج «اقترح لي نشاطًا»)، ومكوّناتها المشتركة مع «المفضلة»:
// شبكة الأنشطة، وبطاقة النشاط، وشرائح التصنيفات، واسم التصنيف بنقطة لونه.

import SwiftUI

/// «أنشطة لك»: تصنيفات للفلترة، وشبكة الأنشطة اللي تناسب الاختيارات.
/// - ما فيه نتائج أبدًا: تارا وزر «غيّر اختياراتك».
/// - ما فيه نتائج في التصنيف المختار: تارا ورسالة، والتصنيفات تبقى ظاهرة.
/// - ما فيه إنترنت: تارا نايمة وشارة «بدون اتصال» وزر «إعادة المحاولة».
/// - تنفتح بالدفع العادي، وداخلها «تارا تدوّر» ثانية ونص قبل ما تطلع النتائج.
/// البطاقة تتكبّر لـ«تفاصيل النشاط» (نفس انتقال المكتبة)، و«ابدأ» موجود في التفاصيل بس.
struct ResultsView: View {
    @Environment(TaraStore.self) private var tara
    @Environment(AppRouter.self) private var router

    /// التصنيف المختار من الشرائح (`nil` = الكل)
    @State private var category: String? = nil
    /// ارتفاع المساحة الظاهرة، عشان «ما فيه أنشطة هنا» تكون بالوسط
    @State private var visibleHeight: CGFloat = 0
    /// ارتفاع الجزء العلوي (الجملة والشرائح)، ينطرح من المساحة الظاهرة
    @State private var topHeight: CGFloat = 0
    /// «تارا تدوّر» داخل الصفحة نفسها، ثانية ونص لكل بحث
    @State private var isSearching = true
    /// آخر بحث عرضنا نتائجه، عشان ما نعيد «تارا تدوّر» لما يرجع المستخدم من التفاصيل
    @State private var loadedSearch: UUID?

    /// كل الأنشطة اللي تناسب الاختيارات
    private var all: [Activity] { tara.suggestions }
    /// الأنشطة بعد فلترة التصنيف المختار
    private var shown: [Activity] {
        all.filter { category == nil || $0.category == category }
    }

    var body: some View {
        Group {
            if isSearching {
                SearchingView()
                    .transition(.opacity)
            } else if !tara.isOnline {
                TaraEmptyState(face: .sleepy,
                               title: "ما فيه اتصال بالإنترنت",
                               message: "تأكد من اتصالك بالإنترنت، وبعدين جرّب مرة ثانية.",
                               buttonTitle: "إعادة المحاولة",
                               action: { router.retrySearch() }) {
                    OfflineBadge()
                }
                .transition(.opacity)
            } else if all.isEmpty {
                TaraEmptyState(face: .surprised,
                               title: "ما لقينا شي يناسبك",
                               message: "جرّب تغيّر اختياراتك ونقترح عليك أشياء جديدة.",
                               buttonTitle: "غيّر اختياراتك",
                               action: { router.showsPreferences = true },
                               floats: false) {
                    SurprisedMarks()
                }
                .transition(.opacity)
            } else {
                results
                    .transition(.opacity)
            }
        }
        .animation(.tara, value: isSearching)
        .background(Color(.systemBackground))
        // عنوان كبير مثل باقي الصفحات: فوق على اليمين، ولما تنزل يصغر ويروح للوسط
        .navigationTitle("أنشطة لك")
        .navigationBarTitleDisplayMode(.large)
        .task(id: router.searchID) {
            // ما نعيد البحث لما يرجع المستخدم من «تفاصيل النشاط»، بس لما يكون بحث جديد
            guard loadedSearch != router.searchID else { return }
            loadedSearch = router.searchID
            isSearching = true
            category = nil
            try? await Task.sleep(for: .seconds(1.5))
            isSearching = false
        }
    }

    /// النتائج: الجملة، والشرائح، والشبكة (أو «ما فيه أنشطة هنا» لو التصنيف فاضي).
    private var results: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("اختر تجربة تناسب وقتك ومزاجك")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, Theme.Spacing.l)

                    CategoryChips(selection: $category)
                        .padding(.vertical, 14)
                }
                .measureHeight($topHeight)

                if shown.isEmpty {
                    // تارا تطلع حتى لو ما فيه أنشطة في هذا التصنيف بس
                    TaraEmptyState(face: .surprised,
                                   title: "ما فيه أنشطة هنا",
                                   message: "ما لقينا أنشطة بهذا التصنيف حسب اختياراتك، جرّب تصنيف ثاني.",
                                   floats: false) {
                        SurprisedMarks()
                    }
                    // تنزل شوي عن التصنيفات، وتاخذ المساحة الباقية تحتها
                    .padding(.top, 56)
                    .frame(height: max(360, visibleHeight - topHeight - Theme.Spacing.xl))
                    .transition(.opacity)
                } else {
                    ActivityGrid(activities: shown, showsDetails: true) { activity in
                        router.discoverPath.append(.activity(activity.id))
                    }
                    // كل تصنيف شبكة جديدة: القديمة تتلاشى والجديدة تظهر بنفس الحركة
                    .id(category ?? "all")
                    .transition(.opacity)
                }
            }
            .padding(.bottom, Theme.Spacing.xl)
            .animation(.tara, value: category)
        }
        .onScrollGeometryChange(for: CGFloat.self) { geo in
            geo.containerSize.height - geo.contentInsets.top - geo.contentInsets.bottom
        } action: { _, height in
            visibleHeight = height
        }
    }
}

/// شارة «ما فيه اتصال» على تارا النايمة، وفوقها «z» مثل المكتبة الفاضية
struct OfflineBadge: View {
    var body: some View {
        ZStack {
            RisingSymbols(kind: .sleep, particles: [
                RisingParticle(x: 111, y: 24, delay: 0, size: 16),
                RisingParticle(x: 126, y: 11, delay: 1, size: 12),
            ])
            Image(systemName: "wifi.slash")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Theme.neutral, in: .circle)
                .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
                .position(x: 34, y: 118)
                .accessibilityHidden(true)
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}

/// علامتين «؟» تطلع فوق تارا المصدومة (داخل مربع ١٥٠ × ١٥٠ مثل باقي الحالات الفاضية)
struct SurprisedMarks: View {
    var body: some View {
        RisingSymbols(kind: .question, particles: [
            RisingParticle(x: 30, y: 30, delay: 0, size: 22),
            RisingParticle(x: 122, y: 22, delay: 1.5, size: 18),
        ])
    }
}

/// اسم التصنيف والنقطة الملوّنة لاصقة جنبه مباشرة (قبله في اتجاه القراءة).
struct CategoryLabel: View {
    /// اسم التصنيف، مثل «فنون»
    let category: String

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(Theme.categoryColor(category))
                .frame(width: 7, height: 7)
            Text(category)
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
    }
}

/// شرائح التصنيفات (الكل + التصنيفات الأربعة) بنقطة لون كل تصنيف.
struct CategoryChips: View {
    /// التصنيف المختار (`nil` = الكل). Binding لأن الصفحة هي اللي تملك القيمة
    @Binding var selection: String?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.s) {
                chip(title: String(localized: "الكل"), value: nil)
                ForEach(Theme.categories, id: \.self) { name in
                    chip(title: name, value: name)
                }
            }
            .padding(.horizontal, Theme.Spacing.l)
        }
    }

    /// شريحة وحدة: بنفسجية لو مختارة، ورمادية لو لا.
    private func chip(title: String, value: String?) -> some View {
        let isOn = selection == value
        return Button {
            selection = value
        } label: {
            HStack(spacing: 6) {
                if let value {
                    Circle()
                        .fill(isOn ? Color.white : Theme.categoryColor(value))
                        .frame(width: 8, height: 8)
                }
                Text(title)
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .frame(height: 34)
            .foregroundStyle(isOn ? Color.white : Color.primary)
            .background(isOn ? Theme.accent : Theme.secondaryFill, in: .capsule)
            .frame(minHeight: 44)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// شبكة بطاقات أنشطة من عمودين (نفسها في «أنشطة لك» و«المفضلة»).
struct ActivityGrid: View {
    /// الأنشطة اللي نعرضها
    let activities: [Activity]
    /// التصنيف والسعر تحت الاسم («أنشطة لك» بس)
    var showsDetails = false
    /// ينادى لما يضغط المستخدم بطاقة (عشان تنفتح التفاصيل)
    let onOpen: (Activity) -> Void

    @Environment(\.zoomNamespace) private var zoom

    var body: some View {
        LazyVGrid(columns: Theme.twoColumns, spacing: Theme.Spacing.m) {
            ForEach(activities) { activity in
                ActivityCard(activity: activity, showsDetails: showsDetails) { onOpen(activity) }
                    .zoomSource(id: activity.id, in: zoom)
            }
        }
        .padding(.horizontal, Theme.Spacing.l)
    }
}

/// بطاقة نشاط موحّدة: الصورة، والاسم، (والتصنيف بنقطة لونه والسعر في «أنشطة لك»)، وزر القلب،
/// وزر «ابدأ» تحت البطاقة (في «أنشطة لك» بس).
/// نفس شكل بطاقات المكتبة (صورة بزوايا ناعمة داخل بطاقة بيضاء).
struct ActivityCard: View {
    /// النشاط اللي نعرضه
    let activity: Activity
    /// التصنيف والسعر وزر «ابدأ» («أنشطة لك» بس، مو المفضلة)
    var showsDetails = false
    /// ينادى لما يضغط المستخدم الصورة أو الاسم
    let onOpen: () -> Void

    @Environment(TaraStore.self) private var tara
    @Environment(ActivityStarter.self) private var starter

    var body: some View {
        VStack(spacing: Theme.Spacing.s) {
            openButton

            // «ابدأ»: نفس منطق «ابدأ النشاط» في التفاصيل (ومع تنبيه لو فيه نشاط ثاني جارٍ)
            if showsDetails {
                Button(tara.status == .ongoing(activity.id) ? "جارٍ الآن" : "ابدأ") {
                    starter.start(activity.id)
                }
                .buttonStyle(TaraButtonStyle(kind: .smallSoft, fullWidth: true))
                .accessibilityLabel(Text(tara.status == .ongoing(activity.id) ? "\(activity.name) جارٍ الآن" : "ابدأ \(activity.name)"))
            }
        }
        .padding(Theme.Spacing.s + 2)
        .taraCard()
        .overlay(alignment: .topTrailing) {
            HeartButton(isOn: tara.isFavorite(activity.id)) { starter.toggleFavorite(activity.id) }
                .padding(8)
        }
    }

    /// الصورة والاسم: الضغط عليها يفتح «تفاصيل النشاط»
    private var openButton: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                Color.clear
                    .aspectRatio(1, contentMode: .fit)
                    .overlay { ActivityImage(name: activity.imageName) }
                    .clipShape(.rect(cornerRadius: Theme.Radius.small, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(activity.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    if showsDetails {
                        HStack(spacing: 6) {
                            CategoryLabel(category: activity.category)
                            Text(verbatim: "·")
                            PriceView(price: activity.price)
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    }
                }
                .padding(.horizontal, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("يفتح تفاصيل النشاط"))
    }

}

#Preview {
    NavigationStack { ResultsView() }
        .environment(TaraStore())
        .environment(AppRouter())
        .environment(BannerCenter())
        .environment(ActivityStarter())
}
