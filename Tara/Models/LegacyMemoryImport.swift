// LegacyMemoryImport.swift
// نقل الذكريات من النسخ القديمة: كانت تنحفظ في ملف JSON مع صور JPEG في Application Support.
// ننقلها مرة وحدة لـ SwiftData وقت فتح التطبيق، وبعدها نحذف المجلد القديم.

import SwiftUI
import SwiftData

/// أداة النقل. تشتغل مع كل فتح للتطبيق، بس ما تسوي شي لو ما فيه ملف قديم.
enum LegacyMemoryImport {
    /// شكل الذكرى في ملف JSON القديم (بس الحقول اللي نحتاجها)
    private struct SavedMemory: Decodable {
        var id: UUID
        var title: String
        var category: String
        var date: Date
        var caption: String
        var mood: String
        /// اسم ملف الصورة داخل المجلد القديم (ممكن ما يكون فيه صورة)
        var photoFilename: String?
    }

    /// ينقل الذكريات القديمة لقاعدة البيانات.
    /// - Returns: معرّفات أنشطة الذكريات المنقولة، عشان تنحسب في «تقدمك».
    @MainActor
    static func run(into context: ModelContext) -> [Activity.ID] {
        let support = URL.applicationSupportDirectory
        let directory = support.appending(path: "TaraMemories", directoryHint: .isDirectory)
        let index = directory.appending(path: "memories.json")
        // ما فيه ملف قديم (المستخدم جديد أو انتقلت بياناته قبل): ما نسوي شي
        guard let data = try? Data(contentsOf: index),
              let saved = try? JSONDecoder().decode([SavedMemory].self, from: data) else { return [] }

        var activities: [Activity.ID] = []
        for item in saved {
            // النسخة القديمة ما كانت تحفظ معرّف النشاط، فنلقاه من اسمه
            let activity = Activity.catalog.first { $0.name == item.title }
            // الصورة: من ملفها القديم (بعد تصغيرها)، ولو ما فيه نرسم صورة النشاط
            let photo = item.photoFilename
                .flatMap { try? Data(contentsOf: directory.appending(path: $0)) }
                .flatMap(PhotoCodec.prepared)
                ?? activity.flatMap { PhotoCodec.render(imageNamed: $0.imageName) }
            // الذكرى الجديدة لازم يكون فيها صورة، فلو ما قدرنا نجيبها نتخطاها
            guard let photo else { continue }

            context.insert(MemoryEntry(id: item.id, activityID: activity?.id ?? "",
                                       title: item.title, category: item.category, date: item.date,
                                       caption: item.caption, mood: Mood(rawValue: item.mood) ?? .neutral,
                                       photo: photo))
            if let activity { activities.append(activity.id) }
        }
        do {
            try context.save()
            // نحذف المجلد القديم بعد ما ينحفظ الجديد، عشان النقل ما يتكرر
            try FileManager.default.removeItem(at: directory)
        } catch {
            print("Tara: legacy import failed: \(error)")
        }
        return activities
    }
}
