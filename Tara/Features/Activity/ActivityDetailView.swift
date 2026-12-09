// ActivityDetailView.swift
// صفحة «تفاصيل النشاط»: تنفتح من بطاقة النشاط (في «أنشطة لك» أو «المفضلة») بانتقال التكبير.

import SwiftUI

/// «تفاصيل النشاط»: نفس ترتيب «تفاصيل الذكرى»: الصورة، والاسم والتصنيف، والوصف،
/// وثلاث بطاقات (التكلفة، يناسب، المدة)، وزر «ابدأ النشاط». والقلب في الشريط.
struct ActivityDetailView: View {
    /// معرّف النشاط اللي نعرضه (نمرر المعرّف بس، والنشاط نجيبه من القائمة)
    let activityID: Activity.ID

    @Environment(TaraStore.self) private var tara
    @Environment(ActivityStarter.self) private var starter

    var body: some View {
        if let activity = Activity.find(activityID) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ActivityImage(name: activity.imageName)
                        .aspectRatio(1, contentMode: .fit)
                        .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))

                    ActivityHeader(name: activity.name, category: activity.category, details: activity.details)

                    HStack(spacing: Theme.Spacing.s) {
                        InfoTile(title: "التكلفة") { PriceView(price: activity.price) }
                        InfoTile(title: "يناسب") { Text(activity.peopleLabel) }
                        InfoTile(title: "المدة") { Text(activity.duration) }
                    }

                    Button(tara.status == .ongoing(activity.id) ? "النشاط جارٍ الآن" : "ابدأ النشاط") {
                        starter.start(activity.id)
                    }
                    .buttonStyle(.taraPrimary)
                    .padding(.top, Theme.Spacing.s)
                }
                .padding(.horizontal, Theme.Spacing.l)
                .padding(.top, Theme.Spacing.s)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Color(.systemBackground))
            .navigationTitle("تفاصيل النشاط")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    FavoriteToolbarButton(isOn: tara.isFavorite(activity.id)) {
                        starter.toggleFavorite(activity.id)
                    }
                }
            }
        }
    }
}

/// الاسم والتصنيف والوصف الكامل.
private struct ActivityHeader: View {
    let name: String
    let category: String
    let details: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.m) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(name)
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                CategoryLabel(category: category)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(details)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// زر القلب في الشريط العلوي: أحمر ممتلي لو النشاط في المفضلة.
private struct FavoriteToolbarButton: View {
    /// هل النشاط في المفضلة؟
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(isOn ? "إزالة من المفضلة" : "أضف للمفضلة", systemImage: isOn ? "heart.fill" : "heart")
                .contentTransition(.symbolEffect(.replace))
        }
        .tint(isOn ? Theme.heart : .primary)
    }
}

/// بطاقة معلومة صغيرة (التكلفة / يناسب / المدة).
struct InfoTile<Value: View>: View {
    /// العنوان الصغير فوق (مثل «التكلفة»)
    let title: LocalizedStringKey
    /// القيمة تحت (أي View، مثل السعر برمز الريال)
    @ViewBuilder var value: () -> Value

    var body: some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            value()
                .font(.footnote.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.small, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { ActivityDetailView(activityID: "tower") }
        .environment(TaraStore())
        .environment(BannerCenter())
        .environment(ActivityStarter())
}
