// PhotoSaver.swift
// حفظ صورة الذكرى في تطبيق الصور (زر التنزيل في صفحة «الصورة»).

import Photos

/// يحفظ صورة في تطبيق الصور (صلاحية «الإضافة فقط»، الأقل طلبًا للخصوصية).
/// يحتاج NSPhotoLibraryAddUsageDescription، وهو موجود في إعدادات المشروع.
enum PhotoSaver {
    /// خطأ: المستخدم ما سمح لتارا تضيف صور
    struct NotAuthorized: Error {}

    /// يطلب الصلاحية (أول مرة بس)، وبعدها يضيف الصورة لتطبيق الصور.
    static func save(_ jpeg: Data) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { throw NotAuthorized() }
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetCreationRequest.forAsset().addResource(with: .photo, data: jpeg, options: nil)
        }
    }
}
