// PhotoCodec.swift
// تجهيز صور الذكريات بدون UIKit (بمكتبة ImageIO من Apple):
// تصغير الصورة قبل الحفظ، وتحويلها لـ JPEG، وفكّها للعرض، وذاكرة مؤقتة للصور المفكوكة.

import SwiftUI
import ImageIO
import UniformTypeIdentifiers

/// أدوات تحويل الصور. كلها دوال ثابتة (static) لأنها ما تحفظ أي حالة.
enum PhotoCodec {
    /// أطول ضلع للصورة المحفوظة بالبكسل: يكفي للعرض والتكبير ويخفف التخزين.
    /// (صورة الكاميرا الأصلية ممكن تكون ٤٠٠٠ بكسل وأكثر)
    static let maxPixelSize = 2048

    /// يصغّر الصورة لـ `maxPixelSize`، ويثبّت اتجاهها (عشان ما تطلع مقلوبة)، ويرجعها JPEG.
    /// - Parameter data: الصورة الأصلية بأي صيغة (JPEG، HEIC، PNG...)
    /// - Returns: JPEG مصغّرة، أو `nil` لو الصورة ما انقرت
    static func prepared(_ data: Data) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            // نسوي نسخة مصغّرة من الصورة كاملة (مو الصورة المصغّرة المخزّنة داخل الملف)
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            // نطبّق اتجاه الكاميرا على البكسلات، فتصير الصورة معدولة دايمًا
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return jpeg(image)
    }

    /// يحوّل صورة (`CGImage`) لملف JPEG.
    /// - Parameter quality: جودة الضغط من ٠ إلى ١ (٠٫٨٥ توازن بين الحجم والوضوح)
    static func jpeg(_ image: CGImage, quality: Double = 0.85) -> Data? {
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil) else {
            return nil
        }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
        return CGImageDestinationFinalize(destination) ? data as Data : nil
    }

    /// يفك ملف الصورة لـ `CGImage` عشان نعرضه بـ `Image(decorative:scale:)`.
    static func decode(_ data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }

    /// يرسم صورة النشاط (من Assets) كأنها صورة ملتقطة بمقاس صورة جوال.
    /// نستخدمها في المحاكي لأنه ما فيه كاميرا، وفي نقل الذكريات القديمة اللي ما لها صورة.
    @MainActor
    static func render(imageNamed name: String) -> Data? {
        let content = ActivityImage(name: name).frame(width: 1080, height: 1350)
        let renderer = ImageRenderer(content: content)
        renderer.scale = 1
        return renderer.cgImage.flatMap { jpeg($0) }
    }
}

/// ذاكرة مؤقتة للصور المفكوكة، عشان ما نفك نفس الصورة كل مرة ينرسم فيها العرض.
/// `NSCache` يمسح الصور تلقائيًا لو احتاج الجهاز ذاكرة.
@MainActor
enum PhotoCache {
    /// الصور المفكوكة، والمفتاح هو معرّف الذكرى
    private static let cache = NSCache<NSUUID, CGImage>()

    /// يرجع صورة الذكرى من الذاكرة المؤقتة، ولو مو موجودة يفكها ويحفظها.
    /// - Parameter data: يرجع بيانات الصورة. على شكل دالة عشان ما نقرا الملف إلا لو احتجناه.
    static func image(for id: UUID, data: () -> Data) -> CGImage? {
        if let cached = cache.object(forKey: id as NSUUID) { return cached }
        guard let image = PhotoCodec.decode(data()) else { return nil }
        cache.setObject(image, forKey: id as NSUUID)
        return image
    }

    /// يمسح صورة ذكرى من الذاكرة المؤقتة (عند حذف الذكرى).
    static func remove(_ id: UUID) {
        cache.removeObject(forKey: id as NSUUID)
    }
}
