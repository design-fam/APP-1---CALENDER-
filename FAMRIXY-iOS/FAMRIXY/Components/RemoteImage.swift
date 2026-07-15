import SwiftUI
import UIKit

/// In-memory image cache shared across the app.
final class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSURL, UIImage>()

    init() {
        cache.countLimit = 200
    }

    func image(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    func insert(_ image: UIImage, for url: URL) {
        cache.setObject(image, forKey: url as NSURL)
    }
}

/// Async image with in-memory caching, shimmer while loading, tap-to-retry
/// on failure, and the FAMRIXY monogram placeholder when no image exists.
struct RemoteImage: View {
    let url: URL?
    var placeholderTitle: String = "FAMRIXY"

    @State private var image: UIImage?
    @State private var failed = false
    @State private var attempt = 0

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else if url == nil {
                MonogramPlaceholder(title: placeholderTitle)
            } else if failed {
                VStack(spacing: 10) {
                    Text("IMAGE UNAVAILABLE")
                        .font(.system(size: 10, weight: .light))
                        .tracking(2)
                        .foregroundStyle(Theme.creamDim)
                    Text("TAP TO RETRY")
                        .font(.system(size: 10, weight: .regular))
                        .tracking(2)
                        .foregroundStyle(Theme.cream)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.cream.opacity(0.04))
                .contentShape(Rectangle())
                .onTapGesture {
                    failed = false
                    attempt += 1
                }
            } else {
                SkeletonBlock()
            }
        }
        .clipped()
        .task(id: attempt) {
            await load()
        }
    }

    private func load() async {
        guard image == nil, let url else { return }
        if let cached = ImageCache.shared.image(for: url) {
            image = cached
            return
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let loaded = UIImage(data: data) else {
                failed = true
                return
            }
            ImageCache.shared.insert(loaded, for: url)
            withAnimation(.easeOut(duration: 0.25)) {
                image = loaded
            }
        } catch {
            failed = true
        }
    }
}

/// Quiet placeholder art for offline pieces: monogram on a subtle gradient.
struct MonogramPlaceholder: View {
    let title: String

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Theme.cream.opacity(0.10), Theme.background],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Text(String(title.prefix(1)))
                .font(.system(size: 64, weight: .ultraLight))
                .foregroundStyle(Theme.creamDim)
        }
    }
}
