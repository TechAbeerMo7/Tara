// EditCaptionSheet.swift
// ورقة «تعديل الوصف» لوصف الذكرى (من صفحة «تفاصيل الذكرى»).

import SwiftUI

/// «تعديل الوصف»: ورقة من تحت بأسلوب iOS.
/// - الشريط: «إلغاء» (✕) يمين، و«تم» (✓) يسار، والعنوان بالوسط.
/// - خلفية الورقة بيضاء ثابتة (مثل باقي أوراق تارا)، ومربع الكتابة رمادي فاتح مثل حقول iOS.
/// - حد أقصى ٢٠٠ حرف، والعدّاد تحت المربع.
struct EditCaptionSheet: View {
    /// ينادى بالوصف الجديد لما يضغط «تم»
    let onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    /// النص وهو يتعدّل
    @State private var text: String
    /// عشان الكيبورد يطلع على طول
    @FocusState private var isFocused: Bool
    /// ارتفاع المحتوى، عشان الورقة تاخذ قده
    @State private var contentHeight: CGFloat = 0

    /// أقصى عدد حروف
    private let limit = 200
    /// الوصف قبل التعديل (زر «تم» يتفعّل بس لو تغيّر)
    private let original: String

    /// - Parameters:
    ///   - caption: الوصف الحالي
    ///   - onSave: وش نسوي بالوصف الجديد
    init(caption: String, onSave: @escaping (String) -> Void) {
        self.original = caption
        self.onSave = onSave
        _text = State(initialValue: caption)
    }

    /// النص بدون مسافات أو أسطر فاضية في أوله وآخره
    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                TextField("اكتب أجمل شي صار في هذي اللحظة", text: $text, axis: .vertical)
                    .font(.body)
                    .lineLimit(5...10)
                    .focused($isFocused)
                    .padding(.horizontal, Theme.Spacing.l)
                    .padding(.vertical, 14)
                    .background(Color(.secondarySystemBackground),
                                in: .rect(cornerRadius: Theme.Radius.small, style: .continuous))
                    .onChange(of: text) { _, newValue in
                        if newValue.count > limit { text = String(newValue.prefix(limit)) }
                    }

                Text(verbatim: "\(text.count.arabic) / \(limit.arabic)")
                    .font(.footnote)
                    .monospacedDigit()
                    .foregroundStyle(text.count >= limit ? Color(.systemRed) : Color.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal, 4)
                    .accessibilityLabel(Text("\(text.count) من \(limit) حرف"))
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.top, Theme.Spacing.s)
            .padding(.bottom, Theme.Spacing.l)
            .measureHeight($contentHeight)
            .frame(maxHeight: .infinity, alignment: .top)
            .navigationTitle("تعديل الوصف")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() } label: {
                        Label("إلغاء", systemImage: "xmark")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        onSave(trimmed)
                        dismiss()
                    } label: {
                        Label("تم", systemImage: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                    .disabled(trimmed == original.trimmingCharacters(in: .whitespacesAndNewlines))
                }
            }
        }
        // قد المحتوى بالضبط، ولأن الكيبورد يطلع على طول، الورقة تطلع فوقه مباشرة
        .fittedSheet(contentHeight: contentHeight)
        .presentationDragIndicator(.visible)
        // خلفية بيضاء ثابتة (مو زجاجية شفافة)، وتصير سوداء في الوضع الداكن
        .presentationBackground(Color(.systemBackground))
        .onAppear { isFocused = true }
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        EditCaptionSheet(caption: "المنظر من جسر السماء وقت الغروب كان أجمل مما توقعت.") { _ in }
    }
    .environment(\.layoutDirection, .rightToLeft)
}
