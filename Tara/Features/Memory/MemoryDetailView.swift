// MemoryDetailView.swift
// صفحة «تفاصيل الذكرى»: تتصفح الذكريات بالسحب، وتعدّل الوصف، وتحذف الذكرى.

import SwiftUI
import SwiftData

/// «تفاصيل الذكرى»: تسحب يمين ويسار بين الذكريات (مثل تطبيق الصور)،
/// والضغط على الصورة يكبّرها. الحذف بتنبيه النظام وبعده إشعار «تم الحذف».
struct MemoryPagerView: View {
    @Environment(LibraryRouter.self) private var router
    @Environment(BannerCenter.self) private var banners
    /// قاعدة البيانات (للحذف)
    @Environment(\.modelContext) private var context
    /// كل الذكريات من الأحدث. `@Query` يحدّث القائمة تلقائيًا لو انضافت أو انحذفت ذكرى
    @Query(MemoryEntry.newestFirst) private var memories: [MemoryEntry]

    /// ورقة «تعديل الوصف» مفتوحة
    @State private var editingCaption = false
    /// تنبيه «حذف الذكرى؟»
    @State private var confirmingDelete = false

    /// الذكرى اللي واقف عليها المستخدم الحين
    private var current: MemoryEntry? {
        memories.first { $0.id == router.currentID }
    }

    var body: some View {
        @Bindable var router = router

        TabView(selection: $router.currentID) {
            ForEach(memories) { memory in
                MemoryDetailPage(memory: memory) { editingCaption = true }
                    .tag(Optional(memory.id))
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(Color(.systemBackground))
        .navigationTitle("تفاصيل الذكرى")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("حذف الذكرى", systemImage: "trash", role: .destructive) {
                    confirmingDelete = true
                }
                .tint(.red)
                .disabled(current == nil)
            }
        }
        .alert("حذف الذكرى؟", isPresented: $confirmingDelete) {
            Button("حذف", role: .destructive) { delete() }
            Button("إلغاء", role: .cancel) {}
        } message: {
            Text("سيتم حذف الذكرى نهائيًا، ولا يمكن التراجع.")
        }
        .sheet(isPresented: $editingCaption) {
            if let current {
                EditCaptionSheet(caption: current.caption) { newCaption in
                    current.caption = newCaption
                    banners.show(.captionUpdated)
                }
            }
        }
    }

    /// يحذف الذكرى الحالية، وينتقل للي بعدها (أو يرجع للمكتبة لو ما بقى شي).
    private func delete() {
        guard let current, let index = memories.firstIndex(of: current) else { return }
        let remaining = memories.filter { $0.id != current.id }
        PhotoCache.remove(current.id)
        context.delete(current)
        if remaining.isEmpty {
            router.popToRoot()
        } else {
            router.currentID = remaining[min(index, remaining.count - 1)].id
        }
        banners.show(.deleted)
    }
}

/// صفحة ذكرى وحدة: الصورة، والاسم والتاريخ والشعور، والوصف.
struct MemoryDetailPage: View {
    let memory: MemoryEntry
    /// يفتح ورقة «تعديل الوصف»
    let onEdit: () -> Void

    @Environment(LibraryRouter.self) private var router
    @Environment(\.zoomNamespace) private var zoom

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Button(action: router.showPhoto) {
                    MemoryImage(memory: memory)
                        .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))
                        .contentShape(.rect(cornerRadius: Theme.Radius.card))
                }
                .buttonStyle(.plain)
                .zoomSource(id: ZoomID.photoID(for: memory.id, current: router.currentID), in: zoom)
                .accessibilityLabel(Text("صورة الذكرى"))
                .accessibilityHint(Text("يكبّر الصورة"))

                MemoryTitleRow(title: memory.title, date: memory.date,
                               category: memory.category, mood: memory.mood)

                MemoryCaption(caption: memory.caption, onEdit: onEdit)
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.top, Theme.Spacing.s)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

/// الاسم، والتاريخ والتصنيف، وبرطمان الشعور.
private struct MemoryTitleRow: View {
    let title: String
    let date: Date
    let category: String
    let mood: Mood

    var body: some View {
        HStack(spacing: Theme.Spacing.m) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 6) {
                    MemoryDateText(date: date)
                    Text(verbatim: "·")
                    CategoryLabel(category: category)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityElement(children: .combine)
            }
            Spacer(minLength: Theme.Spacing.s)
            MoodJar(mood: mood, height: 34)
                .frame(width: 56, height: 56)
                .background(Theme.accentSoft, in: .circle)
                .accessibilityLabel(Text(mood.title))
        }
    }
}

/// «وصفك» وزر «تعديل» أو «إضافة»، وتحته الوصف (أو جملة رمادية لو فاضي).
private struct MemoryCaption: View {
    let caption: String
    let onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("وصفك")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button(caption.isEmpty ? "إضافة" : "تعديل", action: onEdit)
                    .font(.subheadline.weight(.semibold))
                    .frame(minHeight: 44)
                    .accessibilityLabel(Text(caption.isEmpty ? "إضافة وصف" : "تعديل الوصف"))
            }
            .padding(.horizontal, 4)

            Text(caption.isEmpty ? String(localized: "ما كتبت وصف لهذي اللحظة") : caption)
                .foregroundStyle(caption.isEmpty ? .tertiary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 14)
                .padding(.horizontal, Theme.Spacing.l)
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.small, style: .continuous))
        }
    }
}
