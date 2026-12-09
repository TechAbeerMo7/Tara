// Activity.swift
// بيانات الأنشطة اللي تقترحها تارا (ثابتة داخل التطبيق)، ومستوى الطاقة،
// وأدوات صغيرة للأرقام العربية.

import SwiftUI

/// مستوى الطاقة المطلوب للنشاط، وهو نفسه اختيار المستخدم في «اقترح لي نشاطًا».
/// `rawValue` (low/mid/high) هو اللي ينحفظ في الجهاز.
enum Energy: String, CaseIterable, Identifiable, Hashable, Codable {
    case low, mid, high

    /// معرّف لـ `ForEach` و`Picker`
    var id: String { rawValue }

    /// الاسم المعروض للمستخدم
    var title: LocalizedStringResource {
        switch self {
        case .low: "منخفض"
        case .mid: "متوسط"
        case .high: "عالي"
        }
    }
}

/// نشاط وحد من الأنشطة اللي تقترحها تارا.
struct Activity: Identifiable, Hashable {
    /// معرّف ثابت بالإنجليزي (مثل "tower")، ينحفظ في المفضلة والسلسلة واسم الصورة
    let id: String
    /// اسم النشاط المعروض، مثل «زيارة برج المملكة»
    var name: String
    /// وصف كامل لصفحة التفاصيل
    var details: String
    /// التصنيف: خارجية، فنون، استرخاء، رياضة
    var category: String
    /// السعر للشخص بالريال، و٠ يعني مجاني
    var price: Int
    /// المدة المتوقعة كنص، مثل «ساعتين»
    var duration: String
    /// عدد الأشخاص المناسب (يُستخدم في البحث، ويُعرض مثل «١-٢ أشخاص»)
    var people: ClosedRange<Int>
    /// الطاقة اللي يحتاجها النشاط (للبحث)
    var energy: Energy

    /// اسم صورة النشاط في Assets: «Activity-<id>»، مثل «Activity-tower»
    var imageName: String { "Activity-\(id)" }

    /// عدد الأشخاص للعرض: «١ شخص»، «٤ أشخاص»، «١-٢ أشخاص»
    var peopleLabel: String {
        if people.lowerBound == people.upperBound {
            let n = people.lowerBound
            return n == 1 ? "\(n.arabic) شخص" : "\(n.arabic) أشخاص"
        }
        return "\(people.lowerBound.arabic)-\(people.upperBound.arabic) أشخاص"
    }
}

extension Activity {
    /// كل الأنشطة في التطبيق، مرتبة حسب التصنيف.
    /// لإضافة نشاط: أضفه هنا، وأضف صورته في Assets باسم «Activity-<id>».
    static let catalog: [Activity] = [
        // خارجية
        Activity(id: "tower", name: "زيارة برج المملكة",
                 details: "اطلع جسر السماء واستمتع بإطلالة رائعة على مدينة الرياض من الأعلى، خصوصًا وقت الغروب.",
                 category: "خارجية", price: 0, duration: "ساعة", people: 1...2, energy: .low),
        Activity(id: "supermarket", name: "تسوّق من سوبرماركت جديد",
                 details: "روح سوبرماركت ما تروح له عادة، تمشّى بين الرفوف واكتشف منتج أو مكوّن جديد وجربه.",
                 category: "خارجية", price: 50, duration: "٤٥ دقيقة", people: 1...3, energy: .low),
        Activity(id: "bbq", name: "شواء في وادي حنيفة",
                 details: "خذ منقلة وعشاك وانزل وادي حنيفة العصر، في الأماكن المخصصة للشواء، وجلسة بين النخل والهوا العليل.",
                 category: "خارجية", price: 80, duration: "٣ ساعات", people: 2...6, energy: .mid),
        Activity(id: "boulevard", name: "بوليفارد وورلد",
                 details: "لفّ بين مناطق الدول في موسم الرياض، جرّب أكل من بلد ما زرته وشوف العروض اللي في الطريق.",
                 category: "خارجية", price: 100, duration: "٣ ساعات", people: 1...5, energy: .mid),
        Activity(id: "scooter", name: "سكوتر كهربائي",
                 details: "استأجر سكوتر كهربائي ولفّ في الممشى، مشوار خفيف تشوف فيه المكان بزاوية جديدة.",
                 category: "خارجية", price: 30, duration: "٣٠ دقيقة", people: 1...2, energy: .mid),

        // فنون
        Activity(id: "photo", name: "تصوير بالجوال",
                 details: "اختر موضوع واحد مثل الأبواب أو الظلال، وصوّر ١٠ لقطات له في حيّك.",
                 category: "فنون", price: 0, duration: "ساعة", people: 1...3, energy: .low),
        Activity(id: "museum", name: "زيارة متحف",
                 details: "زور متحف قريب وتعرّف على قصص وتاريخ ما تعرفه، واختر قطعة وحدة تعلق في بالك.",
                 category: "فنون", price: 30, duration: "ساعتين", people: 1...5, energy: .mid),
        Activity(id: "paint", name: "رسم",
                 details: "جهّز ألوانك، مائية أو على كانفس، وارسم أي شي يعجبك على راحتك، حتى لو أول مرة ترسم. المهم تستمتع.",
                 category: "فنون", price: 0, duration: "ساعتين", people: 1...4, energy: .low),
        Activity(id: "pottery", name: "ورشة فخار",
                 details: "جرّب تشكّل قطعة فخارية بيديك مع مدرب، وخذها معك ذكرى من التجربة.",
                 category: "فنون", price: 150, duration: "ساعتين", people: 1...3, energy: .mid),
        Activity(id: "cooking", name: "طبخ وصفة جديدة",
                 details: "اختر طبق من مطبخ ما جربته، جيب أغراضه واطبخه بنفسك، وشارك اللي حولك.",
                 category: "فنون", price: 60, duration: "ساعة ونص", people: 1...4, energy: .mid),
        Activity(id: "flowers", name: "تنسيق ورد",
                 details: "اشترِ باقة ورد من أقرب محل، ونسّقها بنفسك في مزهرية، وخلّها لك أو أهدها لأحد تحبه.",
                 category: "فنون", price: 60, duration: "ساعة", people: 1...2, energy: .low),
        Activity(id: "journal", name: "كتابة يوميات",
                 details: "خذ دفتر واكتب عن يومك أو ثلاث أشياء ممتن لها. ما يحتاج ترتيب، اكتب اللي في بالك.",
                 category: "فنون", price: 0, duration: "٢٠ دقيقة", people: 1...1, energy: .low),
        Activity(id: "skill", name: "تعلّم مهارة جديدة",
                 details: "اختر درس قصير أونلاين في شي ودك تتعلمه، وطبّق معه خطوة بسيطة اليوم.",
                 category: "فنون", price: 0, duration: "ساعة", people: 1...1, energy: .low),

        // استرخاء
        Activity(id: "meditation", name: "تأمل وتنفّس",
                 details: "اجلس بمكان مريح، سكّر عيونك وركّز على تنفّسك عشر دقايق. تصفية ذهن سريعة.",
                 category: "استرخاء", price: 0, duration: "١٥ دقيقة", people: 1...2, energy: .low),
        Activity(id: "park", name: "نزهة في الحديقة",
                 details: "خذ لك جلسة هادية في أقرب حديقة، امشِ شوي واستمتع بالهواء والخضرة.",
                 category: "استرخاء", price: 0, duration: "ساعة", people: 1...4, energy: .low),
        Activity(id: "boardGames", name: "ألعاب طاولة مع الأهل",
                 details: "طلّع البلوت أو أي لعبة طاولة واجمع أهلك، ضحك وسوالف بعيد عن الشاشات.",
                 category: "استرخاء", price: 0, duration: "ساعة ونص", people: 2...6, energy: .low),
        Activity(id: "coffee", name: "تجربة قهوة جديدة",
                 details: "زور مقهى ما جربته قبل، واطلب محصول جديد واكتشف نكهته.",
                 category: "استرخاء", price: 45, duration: "٣٠ دقيقة", people: 1...2, energy: .low),
        Activity(id: "spa", name: "سبا ومساج",
                 details: "دلّل نفسك بجلسة استرخاء ومساج، وطلّع تعب الأسبوع كله.",
                 category: "استرخاء", price: 280, duration: "ساعة ونص", people: 1...2, energy: .low),
        Activity(id: "tea", name: "جلسة شاي",
                 details: "جرّب نوع شاي ما ذقته قبل، واجلس عليه على راحتك مع كتاب أو سوالف.",
                 category: "استرخاء", price: 35, duration: "٤٥ دقيقة", people: 1...3, energy: .low),
        Activity(id: "breakfast", name: "فطور برّا البيت",
                 details: "جرّب مكان فطور جديد الصبح، وابدأ يومك بجلسة حلوة وأكل لذيذ.",
                 category: "استرخاء", price: 70, duration: "ساعة", people: 1...4, energy: .low),
        Activity(id: "cinema", name: "سينما",
                 details: "اختر فيلم ينتظره بالك، خذ الفشار واستمتع بتجربة الشاشة الكبيرة.",
                 category: "استرخاء", price: 70, duration: "ساعتين ونص", people: 1...4, energy: .low),
        Activity(id: "elders", name: "سالفة مع كبار العائلة",
                 details: "اجلس مع جدك أو جدتك أو أحد من كبار العائلة، واسألهم عن أيام زمان وسجّل سالفتهم ذكرى.",
                 category: "استرخاء", price: 0, duration: "ساعة", people: 1...3, energy: .low),
        Activity(id: "reading", name: "قراءة في مكتبة عامة",
                 details: "اختر كتاب يشدّك واقرأ في مكان هادي بعيد عن الجوال، ولو كم صفحة بس.",
                 category: "استرخاء", price: 0, duration: "ساعة", people: 1...1, energy: .low),

        // رياضة
        Activity(id: "yoga", name: "يوغا",
                 details: "افرش سجادة يوغا واتبع فيديو للمبتدئين، حركات بسيطة تفك الشد وتهدّي نفسك.",
                 category: "رياضة", price: 0, duration: "٣٠ دقيقة", people: 1...3, energy: .mid),
        Activity(id: "run", name: "جري الصباح",
                 details: "نص ساعة جري خفيف في ممشى قريب منك تعطيك طاقة لبقية اليوم.",
                 category: "رياضة", price: 0, duration: "٣٠ دقيقة", people: 1...4, energy: .high),
        Activity(id: "bike", name: "دراجة هوائية",
                 details: "استأجر دراجة ولفّ في مسار مخصص، وحس بالهواء وأنت تمشي.",
                 category: "رياضة", price: 40, duration: "ساعة", people: 1...4, energy: .mid),
        Activity(id: "bowling", name: "بولينج",
                 details: "تحدّى أصحابك في جولة بولينج، ومين يطيّح كل القوارير أول؟",
                 category: "رياضة", price: 60, duration: "ساعة ونص", people: 2...6, energy: .mid),
        Activity(id: "padel", name: "بادل",
                 details: "احجز ملعب بادل وجرّب مباراة مع أصحابك، لعبة حماسية وسهلة تتعلمها.",
                 category: "رياضة", price: 70, duration: "ساعة", people: 2...4, energy: .high),
        Activity(id: "podcastWalk", name: "تمشية مع بودكاست",
                 details: "شغّل حلقة بودكاست تحبها وامشِ على راحتك في أقرب ممشى، تتعلم شي جديد وأنت تتحرك.",
                 category: "رياضة", price: 0, duration: "٤٥ دقيقة", people: 1...1, energy: .mid),
        Activity(id: "stretching", name: "تمارين إطالة",
                 details: "٢٠ دقيقة إطالة في البيت تريّح جسمك وتفك الشد، بدون أي أدوات.",
                 category: "رياضة", price: 0, duration: "٢٠ دقيقة", people: 1...1, energy: .low),
    ]

    /// يدوّر على النشاط بمعرّفه، ويرجع `nil` لو ما لقاه (أو لو المعرّف `nil`).
    static func find(_ id: String?) -> Activity? {
        catalog.first { $0.id == id }
    }

    /// كم نشاط في التصنيف (لحساب «تقدمك»)
    static func count(in category: String) -> Int {
        catalog.filter { $0.category == category }.count
    }
}

extension Locale {
    /// لغة تارا: عربي بالأرقام العربية (١٢٣) والتقويم الميلادي، مهما كانت لغة الجهاز ومنطقته.
    /// تنحط على التطبيق كله في `TaraApp`.
    static let tara = Locale(identifier: "ar@calendar=gregorian;numbers=arab")
}

extension Int {
    /// الرقم بالأرقام العربية بدون فواصل، مثل «١٥٠».
    /// نستخدمه داخل النصوص اللي نركّبها بأنفسنا (لأن `Text` ما يحوّل الأرقام داخل String).
    var arabic: String {
        formatted(.number.locale(.tara).grouping(.never))
    }
}
