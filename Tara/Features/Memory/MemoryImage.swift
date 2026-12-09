// MemoryImage.swift
// عرض صورة الذكرى: مقصوصة (للبطاقات والتفاصيل) أو كاملة (لصفحة «الصورة»).

import SwiftUI

/// صورة الذكرى مقصوصة على نسبة ثابتة (مربع افتراضيًا)، مثل شبكة تطبيق الصور.
struct MemoryImage: View {
    let memory: MemoryEntry
    /// نسبة العرض للطول (١ = مربع)
    var aspectRatio: CGFloat = 1

    var body: some View {
        Color.clear
            .aspectRatio(aspectRatio, contentMode: .fit)
            .overlay {
                MemoryPhoto(memory: memory)
                    .scaledToFill()
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

/// الصورة كاملة بدون قص (لصفحة «الصورة»).
struct MemoryFullImage: View {
    let memory: MemoryEntry

    var body: some View {
        MemoryPhoto(memory: memory)
            .scaledToFit()
    }
}

/// يفك صورة الذكرى مرة وحدة ويحفظها في الذاكرة المؤقتة.
private struct MemoryPhoto: View {
    let memory: MemoryEntry

    var body: some View {
        if let image = PhotoCache.image(for: memory.id, data: { memory.photo }) {
            Image(decorative: image, scale: 1)
                .resizable()
        } else {
            Theme.card
        }
    }
}
