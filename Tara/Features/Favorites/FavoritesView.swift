// FavoritesView.swift
// تبويب «المفضلة»: الأنشطة اللي حفظها المستخدم بالقلب، أو حالة فاضية لو ما فيه.

import SwiftUI

/// تبويب «المفضلة»: الأنشطة اللي حفظها المستخدم بالقلب ← «تفاصيل النشاط» (بانتقال التكبير).
struct FavoritesTab: View {
    @Environment(AppRouter.self) private var router
    /// مساحة أسماء انتقال التكبير بين البطاقة والتفاصيل
    @Namespace private var zoom

    var body: some View {
        @Bindable var router = router

        NavigationStack(path: $router.favoritesPath) {
            FavoritesView()
                .navigationDestination(for: DiscoverRoute.self) { route in
                    switch route {
                    case .activity(let id):
                        ActivityDetailView(activityID: id)
                            .zoomDestination(id: id, in: zoom)
                    case .results:
                        ResultsView()
                    }
                }
        }
        .environment(\.zoomNamespace, zoom)
    }
}

/// «المفضلة»: نفس شبكة «أنشطة لك»، أو تارا والقلوب لما تكون فاضية.
struct FavoritesView: View {
    @Environment(TaraStore.self) private var tara
    @Environment(AppRouter.self) private var router

    var body: some View {
        let favorites = tara.favoriteActivities

        Group {
            if favorites.isEmpty {
                TaraEmptyState(
                    face: .happy,
                    title: "ما عندك مفضلة للحين",
                    message: "احفظ الأنشطة اللي تعجبك بالقلب، وارجع لها بأي وقت."
                ) {
                    // قلوب تطلع لفوق (نفس أماكنها في التصميم داخل مربع ١٥٠ × ١٥٠)
                    RisingSymbols(kind: .heart, particles: [
                        RisingParticle(x: 38, y: 16, delay: 0, size: 15),
                        RisingParticle(x: 112, y: 28, delay: 1.4, size: 15),
                    ])
                }
                .transition(.opacity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                        Text(countText(favorites.count))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, Theme.Spacing.l)

                        ActivityGrid(activities: favorites) { activity in
                            router.favoritesPath.append(.activity(activity.id))
                        }
                    }
                    .padding(.bottom, Theme.Spacing.xl)
                }
            }
        }
        .animation(.tara, value: tara.favorites)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .navigationTitle("المفضلة")
    }

    /// «مفضلة واحدة محفوظة» أو «٣ مفضلات محفوظة»
    private func countText(_ n: Int) -> String {
        n == 1 ? String(localized: "مفضلة واحدة محفوظة") : "\(n.arabic) مفضلات محفوظة"
    }
}

#Preview {
    FavoritesTab()
        .environment(TaraStore())
        .environment(AppRouter())
        .environment(BannerCenter())
        .environment(ActivityStarter())
        .environment(\.layoutDirection, .rightToLeft)
}
