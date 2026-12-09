// DocumentSheet.swift
// ورقة «وثّق لحظتك»: يوثّق المستخدم النشاط اللي خلّصه بصورة ووصف وشعور،
// وتنحفظ كذكرى في المكتبة (SwiftData).

import SwiftUI
import SwiftData
import AVFoundation
import PhotosUI

/// «وثّق لحظتك»: صورة (اختيارية) من الكاميرا أو الصور، ووصف (اختياري)، وشعور (إجباري).
/// لو ما أضاف المستخدم صورة، تنحفظ الذكرى بصورة النشاط نفسه.
/// الإغلاق وفيه تعديلات يطلع تنبيه «تجاهل اللحظة؟».
struct DocumentSheet: View {
    @Environment(TaraStore.self) private var tara
    @Environment(BannerCenter.self) private var banners
    /// قاعدة البيانات، عشان نضيف الذكرى
    @Environment(\.modelContext) private var context
    /// يسكّر الورقة
    @Environment(\.dismiss) private var dismiss
    /// يفتح رابط (إعدادات الكاميرا)
    @Environment(\.openURL) private var openURL

    /// الصورة المختارة (JPEG مصغّرة) اللي بتنحفظ
    @State private var photo: Data?
    /// نسخة مفكوكة من الصورة للعرض، عشان ما نفكها مع كل حرف يكتبه المستخدم
    @State private var preview: CGImage?
    /// الوصف (اختياري)
    @State private var caption = ""
    /// الشعور (إجباري)
    @State private var mood: Mood?
    /// الكاميرا مفتوحة
    @State private var showsCamera = false
    /// ألبوم الصور مفتوح
    @State private var showsLibrary = false
    /// الصورة اللي اختارها من الألبوم (قبل ما نحمّلها)
    @State private var libraryItem: PhotosPickerItem?
    /// تنبيه «تجاهل اللحظة؟»
    @State private var confirmingDiscard = false
    /// تنبيه «تارا تحتاج الكاميرا» (لو الصلاحية مقفلة)
    @State private var cameraDenied = false
    /// ارتفاع المحتوى، عشان الورقة تاخذ قده
    @State private var contentHeight: CGFloat = 0

    /// النشاط اللي نوثّقه (الحالي)
    private var activity: Activity? { tara.currentActivity }

    /// فيه شي كتبه أو اختاره المستخدم؟ (لو نعم، الإغلاق يسأل قبل)
    private var isDirty: Bool {
        photo != nil || !caption.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || mood != nil
    }

    /// زر الحفظ يتفعّل لما يختار الشعور (الصورة اختيارية)
    private var canSave: Bool { mood != nil }

    /// الجملة الصغيرة تحت: وش باقي عشان يقدر يحفظ
    private var hint: LocalizedStringKey {
        if mood == nil { return "اختر شعورك عشان تحفظ الذكرى" }
        if photo == nil { return "جاهز للحفظ، وبنحط صورة النشاط لأنك ما أضفت صورة" }
        return "جاهز للحفظ"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("احفظ ذكرى تجربتك وشعورك عنها")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    if let activity {
                        DocumentActivityRow(activity: activity)
                    }

                    PhotoField(image: preview,
                               onCamera: capture,
                               onLibrary: { showsLibrary = true })

                    CaptionField(caption: $caption)

                    MoodPicker(mood: $mood)

                    Text(hint)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, Theme.Spacing.l)
                .measureHeight($contentHeight)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                Button("حفظ الذكرى", action: save)
                    .buttonStyle(.taraPrimary)
                    .disabled(!canSave)
                    .padding(.horizontal, 20)
                    .padding(.vertical, Theme.Spacing.s)
                    .background(Color(.systemBackground))
            }
            .navigationTitle("وثّق لحظتك")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إغلاق", systemImage: "xmark", role: .cancel, action: close)
                }
            }
        }
        .fittedSheet(contentHeight: contentHeight, extra: 70)
        .presentationDragIndicator(.visible)
        .presentationBackground(Color(.systemBackground))
        .interactiveDismissDisabled(isDirty)
        .alert("تجاهل اللحظة؟", isPresented: $confirmingDiscard) {
            Button("تجاهل", role: .destructive) { dismiss() }
            Button("متابعة التوثيق", role: .cancel) {}
        } message: {
            Text("إذا خرجت الآن، ما راح تنحفظ صورتك ولا ملاحظاتك.")
        }
        .alert("تارا تحتاج الكاميرا", isPresented: $cameraDenied) {
            Button("فتح الإعدادات") {
                if let url = CameraPicker.settingsURL { openURL(url) }
            }
            Button("ليس الآن", role: .cancel) {}
        } message: {
            Text("عشان توثّق لحظتك بصورة، اسمح لتارا تستخدم الكاميرا من الإعدادات.")
        }
        .photosPicker(isPresented: $showsLibrary, selection: $libraryItem, matching: .images)
        .task(id: libraryItem) {
            guard let item = libraryItem else { return }
            if let data = try? await item.loadTransferable(type: Data.self) {
                setPhoto(data)
            }
            libraryItem = nil
        }
        .fullScreenCover(isPresented: $showsCamera) {
            CameraPicker(onCapture: setPhoto)
                .ignoresSafeArea()
        }
    }

    // MARK: الإجراءات

    /// يجهّز الصورة (يصغّرها) ويحطها في الورقة، سواء جات من الكاميرا أو الألبوم.
    private func setPhoto(_ data: Data) {
        guard let prepared = PhotoCodec.prepared(data) else { return }
        withAnimation(.tara) {
            photo = prepared
            preview = PhotoCodec.decode(prepared)
        }
    }

    /// زر ✕: يسكّر مباشرة لو ما فيه شي، وإلا يسأل «تجاهل اللحظة؟».
    private func close() {
        if isDirty { confirmingDiscard = true } else { dismiss() }
    }

    /// «التقاط صورة»: يتأكد من صلاحية الكاميرا ويفتحها، أو يطلع تنبيه لو مقفلة.
    private func capture() {
        // المحاكي ما فيه كاميرا: نستخدم صورة النشاط بدالها
        guard CameraPicker.isAvailable else {
            if let activity, let data = PhotoCodec.render(imageNamed: activity.imageName) {
                setPhoto(data)
            }
            return
        }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            showsCamera = true
        case .notDetermined:
            Task {
                if await AVCaptureDevice.requestAccess(for: .video) {
                    showsCamera = true
                } else {
                    cameraDenied = true
                }
            }
        default:
            cameraDenied = true
        }
    }

    /// «حفظ الذكرى»: يضيفها لقاعدة البيانات، ويمسح النشاط الحالي، ويطلع إشعار.
    /// لو فشل الحفظ يطلع إشعار فيه زر «إعادة».
    private func save() {
        guard let mood, let activity else { return }
        // ما أضاف صورة: نحفظ صورة النشاط نفسه، فتطلع في المكتبة مثل أي ذكرى
        guard let photo = photo ?? PhotoCodec.render(imageNamed: activity.imageName) else {
            banners.show(.saveFailed { save() })
            return
        }
        let text = caption.trimmingCharacters(in: .whitespacesAndNewlines)
        context.insert(MemoryEntry(activity: activity, caption: text, mood: mood, photo: photo))
        do {
            try context.save()
            tara.clearActivity()
            banners.show(.saved)
            dismiss()
        } catch {
            banners.show(.saveFailed { save() })
        }
    }
}

// MARK: - الأقسام

/// صف صغير فيه صورة النشاط واسمه وتصنيفه.
private struct DocumentActivityRow: View {
    let activity: Activity

    var body: some View {
        HStack(spacing: 10) {
            ActivityImage(name: activity.imageName)
                .frame(width: 34, height: 34)
                .clipShape(.rect(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text(activity.name)
                    .font(.footnote.bold())
                Text("اليوم · \(activity.category)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.small, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// زر «أضف صورة» بقائمة (الكاميرا أو الصور)، أو الصورة المختارة مع «تغيير الصورة».
private struct PhotoField: View {
    /// الصورة المختارة مفكوكة للعرض (`nil` = للحين ما اختار)
    let image: CGImage?
    /// «التقاط صورة»
    let onCamera: () -> Void
    /// «اختيار من الصور»
    let onLibrary: () -> Void

    var body: some View {
        if let image {
            Image(decorative: image, scale: 1)
                .resizable()
                .scaledToFill()
                .frame(height: 190)
                .frame(maxWidth: .infinity)
                .clipShape(.rect(cornerRadius: Theme.Radius.small, style: .continuous))
                .overlay(alignment: .bottomTrailing) {
                    Menu {
                        menuItems
                    } label: {
                        Text("تغيير الصورة")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .frame(height: 30)
                            // خلفية زجاجية شفافة داكنة، عشان الكلام الأبيض يبان فوق أي صورة
                            .background(.ultraThinMaterial, in: .capsule)
                            .environment(\.colorScheme, .dark)
                    }
                    .padding(10)
                }
                .transition(.opacity)
                .accessibilityLabel(Text("صورة اللحظة"))
        } else {
            Menu {
                menuItems
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "camera")
                        .font(.title3)
                    Text("أضف صورة \(Text("(اختياري)").fontWeight(.regular).foregroundStyle(.secondary))")
                        .font(.footnote.bold())
                        .padding(.top, 2)
                    Text("لو ما أضفت صورة، بنحط صورة النشاط")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1.5)
                }
                .contentShape(.rect(cornerRadius: Theme.Radius.small))
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text("التقط صورة أو اخترها من الصور"))
        }
    }

    /// خيارات القائمة (نفسها في «أضف صورة» و«تغيير الصورة»)
    @ViewBuilder
    private var menuItems: some View {
        Button("التقاط صورة", systemImage: "camera", action: onCamera)
        Button("اختيار من الصور", systemImage: "photo.on.rectangle", action: onLibrary)
    }
}

/// حقل الوصف. الإطار يصير بنفسجي وقت الكتابة.
private struct CaptionField: View {
    @Binding var caption: String
    /// هل المستخدم يكتب في الحقل الحين؟
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("وصف \(Text("(اختياري)").fontWeight(.regular).foregroundStyle(.secondary))")
                .font(.footnote.bold())
            TextField("كيف كانت تجربتك؟ اكتب أجمل لحظة عشتها...", text: $caption, axis: .vertical)
                .font(.subheadline)
                .lineLimit(3...6)
                .focused($isFocused)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.small, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.small, style: .continuous)
                        .strokeBorder(Theme.accent, lineWidth: isFocused ? 1.5 : 0)
                }
                .accessibilityLabel(Text("وصف الذكرى"))
        }
    }
}

/// اختيار الشعور: دائرة فيها البرطمان، والمختار بإطار بنفسجي.
private struct MoodPicker: View {
    @Binding var mood: Mood?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("كيف كانت تجربتك؟")
                .font(.footnote.bold())
            Text("اختر الشعور اللي يعبّر عن تجربتك")
                .font(.caption2)
                .foregroundStyle(.secondary)

            HStack(spacing: 0) {
                ForEach(Mood.allCases) { option in
                    let isOn = mood == option
                    Button {
                        withAnimation(.tara) { mood = option }
                    } label: {
                        VStack(spacing: 4) {
                            MoodJar(mood: option, height: 44)
                                .frame(width: 64, height: 64)
                                .background(isOn ? Theme.accentSoft : Theme.card, in: .circle)
                                .overlay {
                                    Circle().strokeBorder(Theme.accent, lineWidth: isOn ? 2.5 : 0)
                                }
                            Text(option.title)
                                .font(.footnote.weight(isOn ? .semibold : .regular))
                                .foregroundStyle(isOn ? Theme.accentInk : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.top, 10)
        }
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        DocumentSheet()
    }
    .environment(TaraStore())
    .environment(BannerCenter())
    .modelContainer(for: MemoryEntry.self, inMemory: true)
}
