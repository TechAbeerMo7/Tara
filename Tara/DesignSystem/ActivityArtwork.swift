// ActivityArtwork.swift
// عرض صورة النشاط من Assets بطريقة موحّدة في كل التطبيق (البطاقات، والتفاصيل، والصفوف).

import SwiftUI

/// صورة النشاط من Assets: تعبّي المساحة وتنقص الزايد من الأطراف.
struct ActivityImage: View {
    /// اسم الصورة في Assets (عادة `activity.imageName`)
    let name: String

    var body: some View {
        // `Color.clear` ياخذ المساحة اللي يعطيه إياها الأب، والصورة تعبّيها من فوق
        Color.clear
            .overlay {
                Image(name)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

#Preview {
    LazyVGrid(columns: [.init(), .init()]) {
        ForEach(Activity.catalog) { activity in
            ActivityImage(name: activity.imageName)
                .aspectRatio(1, contentMode: .fit)
                .clipShape(.rect(cornerRadius: 16))
        }
    }
    .padding()
}
