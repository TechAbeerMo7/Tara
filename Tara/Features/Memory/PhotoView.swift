// PhotoView.swift
// صفحة «الصورة»: صورة الذكرى كاملة مع التقريب والتنزيل.

import SwiftUI
import SwiftData

/// «الصورة»: تنفتح بانتقال تكبير من «تفاصيل الذكرى»، وتسحب يمين ويسار بين الصور،
/// وتقرّب بإصبعين أو بالضغط مرتين. زر التنزيل يحفظها في تطبيق الصور.
struct PhotoPagerView: View {
    @Environment(LibraryRouter.self) private var router
    @Environment(BannerCenter.self) private var banners
    /// كل الذكريات (نفس ترتيب صفحة التفاصيل عشان السحب يتزامن)
    @Query(MemoryEntry.newestFirst) private var memories: [MemoryEntry]

    /// التنزيل شغّال (يطلع مؤشر تحميل بدل الزر)
    @State private var isSaving = false

    var body: some View {
        @Bindable var router = router

        TabView(selection: $router.currentID) {
            ForEach(memories) { memory in
                ZoomablePhoto(memory: memory)
                    .tag(Optional(memory.id))
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(Color(.systemBackground))
        .navigationTitle("الصورة")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await download() }
                } label: {
                    if isSaving {
                        ProgressView()
                    } else {
                        Label("تنزيل الصورة", systemImage: "arrow.down.to.line")
                    }
                }
                .disabled(isSaving)
            }
        }
    }

    /// يحفظ صورة الذكرى الحالية في تطبيق الصور ويطلع إشعار بالنتيجة.
    private func download() async {
        guard !isSaving, let memory = memories.first(where: { $0.id == router.currentID }) else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            try await PhotoSaver.save(memory.photo)
            banners.show(.downloaded)
        } catch {
            banners.show(.downloadFailed)
        }
    }
}

/// صورة قابلة للتقريب. وهي مقرّبة، السحب يحرّك الصورة بدل ما يقلب الصفحة.
struct ZoomablePhoto: View {
    let memory: MemoryEntry

    /// التقريب الثابت بعد ما يشيل المستخدم أصابعه (١ = بدون تقريب)
    @State private var scale: CGFloat = 1
    /// التقريب وقت ما الأصابع على الشاشة (يرجع ١ تلقائيًا لما يخلص)
    @GestureState private var pinch: CGFloat = 1
    /// مكان الصورة بعد التحريك
    @State private var offset: CGSize = .zero
    /// التحريك وقت السحب
    @GestureState private var drag: CGSize = .zero

    /// أقصى تقريب (٤ أضعاف)
    private let maxScale: CGFloat = 4

    var body: some View {
        MemoryFullImage(memory: memory)
            .scaleEffect(scale * pinch)
            .offset(x: offset.width + drag.width, y: offset.height + drag.height)
            .gesture(magnify)
            .highPriorityGesture(pan, including: scale > 1 ? .all : .none)
            .onTapGesture(count: 2) { toggleZoom() }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .contentShape(.rect)
            .onDisappear {
                scale = 1
                offset = .zero
            }
            .accessibilityElement()
            .accessibilityLabel(Text("صورة \(memory.title)"))
            .accessibilityAddTraits(.isImage)
    }

    /// التقريب بإصبعين
    private var magnify: some Gesture {
        MagnifyGesture()
            .updating($pinch) { value, state, _ in state = value.magnification }
            .onEnded { value in
                let newScale = min(max(scale * value.magnification, 1), maxScale)
                withAnimation(.tara) {
                    scale = newScale
                    if newScale == 1 { offset = .zero }
                }
            }
    }

    /// تحريك الصورة وهي مقرّبة
    private var pan: some Gesture {
        DragGesture()
            .updating($drag) { value, state, _ in state = value.translation }
            .onEnded { value in
                offset.width += value.translation.width
                offset.height += value.translation.height
            }
    }

    /// الضغط مرتين: يقرّب، ولو مقرّبة يرجعها
    private func toggleZoom() {
        withAnimation(.tara) {
            if scale > 1 {
                scale = 1
                offset = .zero
            } else {
                scale = 2.5
            }
        }
    }
}
