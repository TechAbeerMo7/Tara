// CameraPicker.swift
// الكاميرا: نغلّف كاميرا iOS الجاهزة (من UIKit) عشان نستخدمها داخل SwiftUI.

import SwiftUI
import UIKit

/// كاميرا iOS الجاهزة. هذا المكان الوحيد اللي نستخدم فيه UIKit، لأن SwiftUI ما فيه كاميرا.
struct CameraPicker: UIViewControllerRepresentable {
    /// الصورة الملتقطة كـ JPEG
    let onCapture: (Data) -> Void
    @Environment(\.dismiss) private var dismiss

    /// المحاكي ما فيه كاميرا
    static var isAvailable: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    /// صفحة إعدادات تارا (لو الكاميرا مقفلة)
    static var settingsURL: URL? { URL(string: UIApplication.openSettingsURLString) }

    /// ينشئ شاشة الكاميرا مرة وحدة.
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    /// ما نحتاج نحدّث الكاميرا بعد ما تنفتح.
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    /// الـ Coordinator يستقبل نتيجة الكاميرا (UIKit يرسلها عن طريق delegate).
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    @MainActor
    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        /// المستخدم صوّر واختار «استخدام الصورة».
        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage, let data = image.jpegData(compressionQuality: 0.9) {
                parent.onCapture(data)
            }
            parent.dismiss()
        }

        /// المستخدم ضغط «إلغاء».
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
