// LibraryView.swift
// تبويب «المكتبة»: شبكة الذكريات المحفوظة، والتنقل لتفاصيلها وصورها.

import SwiftUI
import SwiftData

/// التنقل داخل تبويب المكتبة، والذكرى المعروضة الحين
/// (عشان صفحة التفاصيل وصفحة الصورة يتنقلون مع بعض بالسحب).
@MainActor
@Observable
final class LibraryRouter {
    /// الصفحات المفتوحة فوق المكتبة
    var path: [LibraryRoute] = []
    /// الذكرى اللي واقف عليها المستخدم الحين
    var currentID: UUID?

    /// يفتح «تفاصيل الذكرى» على ذكرى معيّنة
    func open(_ id: UUID) {
        currentID = id
        path.append(.memory)
    }

    /// يفتح صفحة «الصورة» للذكرى الحالية
    func showPhoto() { path.append(.photo) }
    /// يرجع لشبكة المكتبة
    func popToRoot() { path.removeAll() }
}

/// «المكتبة»: شبكة الذكريات، أو تارا النايمة لما تكون فاضية.
struct LibraryView: View {
    @Environment(AppRouter.self) private var app
    /// كل الذكريات من الأحدث (تتحدّث تلقائيًا)
    @Query(MemoryEntry.newestFirst) private var memories: [MemoryEntry]
    /// مساحة أسماء انتقال التكبير بين البطاقة والتفاصيل والصورة
    @Namespace private var zoom

    var body: some View {
        @Bindable var router = app.library

        NavigationStack(path: $router.path) {
            ZStack {
                if memories.isEmpty {
                    EmptyLibraryView()
                        .transition(.opacity)
                } else {
                    MemoryGrid(memories: memories)
                }
            }
            .animation(.tara, value: memories.isEmpty)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground))
            .navigationTitle("المكتبة")
            .navigationDestination(for: LibraryRoute.self) { route in
                switch route {
                case .memory:
                    MemoryPagerView()
                        .zoomDestination(id: ZoomID.card, in: zoom)
                case .photo:
                    PhotoPagerView()
                        .zoomDestination(id: ZoomID.photo, in: zoom)
                }
            }
        }
        .environment(app.library)
        .environment(\.zoomNamespace, zoom)
    }
}

/// عدد الذكريات، وشبكة بطاقاتها من عمودين.
private struct MemoryGrid: View {
    let memories: [MemoryEntry]

    @Environment(LibraryRouter.self) private var router
    @Environment(\.zoomNamespace) private var zoom

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                Text(countText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: Theme.twoColumns, spacing: Theme.Spacing.l) {
                    ForEach(memories) { memory in
                        Button {
                            router.open(memory.id)
                        } label: {
                            MemoryCard(memory: memory)
                        }
                        .buttonStyle(.plain)
                        .zoomSource(id: ZoomID.cardID(for: memory.id, current: router.currentID), in: zoom)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.bottom, Theme.Spacing.xl)
        }
    }

    /// «ذكرى واحدة محفوظة» أو «٣ ذكريات محفوظة»
    private var countText: String {
        let n = memories.count
        return n == 1 ? String(localized: "ذكرى واحدة محفوظة") : "\(n.arabic) ذكريات محفوظة"
    }
}

/// بطاقة ذكرى: الصورة والاسم والتاريخ.
struct MemoryCard: View {
    let memory: MemoryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            MemoryImage(memory: memory)
                .clipShape(.rect(cornerRadius: Theme.Radius.small, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(memory.title)
                    .font(.headline)
                    .lineLimit(1)
                MemoryDateText(date: memory.date)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)
        }
        .padding(Theme.Spacing.s + 2)
        .taraCard()
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("يفتح تفاصيل الذكرى"))
    }
}

/// تاريخ الذكرى ووقتها، مثل «١٧ نوفمبر ٢٠٢٦، ٦:٤٢ م».
struct MemoryDateText: View {
    let date: Date

    var body: some View {
        Text("\(date, format: .dateTime.day().month(.wide).year())، \(date, format: .dateTime.hour().minute())")
    }
}

#Preview {
    LibraryView()
        .environment(AppRouter())
        .environment(BannerCenter())
        .modelContainer(for: MemoryEntry.self, inMemory: true)
}
