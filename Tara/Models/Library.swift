// Library.swift
// بيانات المكتبة: الشعور، والذكرى (`MemoryEntry`) المحفوظة بـ SwiftData،
// ومسارات تبويب المكتبة، وأدوات انتقال التكبير (zoom) بين البطاقة والصفحة.

import SwiftUI
import SwiftData

/// شعور المستخدم عن اللحظة (يختاره في «وثّق لحظتك»)، ولكل شعور برطمان (`MoodJar`).
enum Mood: String, CaseIterable, Identifiable, Hashable {
    case loved, neutral, disliked

    /// معرّف لـ `ForEach`
    var id: String { rawValue }

    /// الاسم المعروض تحت البرطمان
    var title: LocalizedStringResource {
        switch self {
        case .loved: "استمتعت"
        case .neutral: "عادي"
        case .disliked: "لم أستمتع"
        }
    }
}

/// ذكرى = نشاط موثّق بصورة ووصف وشعور. محفوظة في الجهاز بـ SwiftData.
/// `@Model` يخلي SwiftData يحفظ الكلاس ويراقب تغييراته: أي تعديل (مثل الوصف) ينحفظ تلقائيًا.
@Model
final class MemoryEntry {
    /// معرّف فريد للذكرى (يُستخدم في التنقل وانتقال التكبير والذاكرة المؤقتة للصور)
    @Attribute(.unique) var id: UUID
    /// معرّف النشاط، مثل "tower"
    var activityID: String
    /// اسم النشاط وقت التوثيق
    var title: String
    /// تصنيف النشاط وقت التوثيق
    var category: String
    /// وقت حفظ الذكرى
    var date: Date
    /// وصف المستخدم (ممكن يكون فاضي)
    var caption: String
    /// الشعور كنص (`Mood.rawValue`)، لأن SwiftData يحفظ الأنواع البسيطة أسهل
    var moodValue: String
    /// الصورة (JPEG مصغّرة). `externalStorage` يحفظها كملف خارج قاعدة البيانات عشان تبقى خفيفة
    @Attribute(.externalStorage) var photo: Data

    init(id: UUID = UUID(), activityID: String, title: String, category: String,
         date: Date = .now, caption: String, mood: Mood, photo: Data) {
        self.id = id
        self.activityID = activityID
        self.title = title
        self.category = category
        self.date = date
        self.caption = caption
        self.moodValue = mood.rawValue
        self.photo = photo
    }

    /// ينشئ ذكرى من نشاط مباشرة (ياخذ منه المعرّف والاسم والتصنيف).
    convenience init(activity: Activity, caption: String, mood: Mood, photo: Data) {
        self.init(activityID: activity.id, title: activity.name, category: activity.category,
                  caption: caption, mood: mood, photo: photo)
    }

    /// الشعور كـ `Mood`، ولو القيمة المحفوظة غريبة يرجع «عادي»
    var mood: Mood { Mood(rawValue: moodValue) ?? .neutral }
}

extension MemoryEntry {
    /// طلب جلب الذكريات من الأحدث للأقدم (يُستخدم مع `@Query` في المكتبة والتفاصيل والصورة)
    static var newestFirst: FetchDescriptor<MemoryEntry> {
        FetchDescriptor(sortBy: [SortDescriptor(\.date, order: .reverse)])
    }
}

/// مسارات تبويب المكتبة: المكتبة ← تفاصيل الذكرى ← الصورة.
/// الذكرى المعروضة نفسها في `LibraryRouter.currentID`، عشان السحب في الصفحتين يبقى متزامن.
enum LibraryRoute: Hashable {
    case memory
    case photo
}

extension EnvironmentValues {
    /// مساحة أسماء انتقال التكبير (zoom). كل تبويب ينشئ وحدة ويمررها لشاشاته،
    /// عشان البطاقة والصفحة اللي تنفتح منها يعرفون بعض.
    @Entry var zoomNamespace: Namespace.ID? = nil
}

extension View {
    /// يعلّم العنصر كمصدر لانتقال التكبير (البطاقة اللي تتكبّر منها الصفحة).
    /// لو ما فيه مساحة أسماء (مثل المعاينات) يرجع العنصر بدون تغيير.
    @ViewBuilder
    func zoomSource(id: some Hashable, in namespace: Namespace.ID?) -> some View {
        if let namespace {
            matchedTransitionSource(id: id, in: namespace)
        } else {
            self
        }
    }

    /// يخلي الصفحة تنفتح بانتقال التكبير من المصدر اللي له نفس المعرّف.
    @ViewBuilder
    func zoomDestination(id: some Hashable, in namespace: Namespace.ID?) -> some View {
        if let namespace {
            navigationTransition(.zoom(sourceID: id, in: namespace))
        } else {
            self
        }
    }
}

/// معرّفات انتقال التكبير. الذكرى المعروضة تاخذ معرّف ثابت، فلو سحب المستخدم لذكرى ثانية
/// ورجع، الصفحة تصغر لبطاقتها هي (مثل تطبيق الصور).
enum ZoomID {
    /// معرّف بطاقة الذكرى المعروضة حاليًا
    static let card = "current-card"
    /// معرّف صورة الذكرى المعروضة حاليًا
    static let photo = "current-photo"

    /// معرّف بطاقة ذكرى في الشبكة: الثابت لو هي المعروضة، وإلا معرّف خاص فيها
    static func cardID(for id: UUID, current: UUID?) -> String {
        id == current ? card : "card-\(id.uuidString)"
    }

    /// معرّف صورة ذكرى في صفحة التفاصيل، بنفس الفكرة
    static func photoID(for id: UUID, current: UUID?) -> String {
        id == current ? photo : "photo-\(id.uuidString)"
    }
}
