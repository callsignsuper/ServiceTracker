import SwiftUI

/// A single card in the household activity feed.
struct FeedCardView: View {
    let event: HouseholdEvent
    var heroNamespace: Namespace.ID? = nil
    @State private var showPhotoFullScreen = false
    @State private var lastReaction: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                memberAvatar

                VStack(alignment: .leading, spacing: 2) {
                    Text(event.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .lineLimit(2)
                    if let subtitle = event.subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 0)

                if let assetType = event.assetType {
                    AssetIconView(type: assetType, size: 32)
                } else {
                    Image(systemName: event.type.systemImage)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .frame(width: 32, height: 32)
                }
            }

            if let photoData = event.photoData, let uiImage = UIImage(data: photoData) {
                let photoView = Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .onTapGesture { showPhotoFullScreen = true }
                    .accessibilityLabel("Completion photo, tap to enlarge")

                if let ns = heroNamespace {
                    photoView
                        .matchedGeometryEffect(id: "photo-\(event.id)", in: ns, isSource: true)
                } else {
                    photoView
                }
            }

            HStack {
                Text(event.timestamp.relativeShort)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Spacer()
                if let reaction = lastReaction {
                    Text(reaction)
                        .font(.title3)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        }
        .contextMenu {
            reactionMenu
        }
        .fullScreenCover(isPresented: $showPhotoFullScreen) {
            if let photoData = event.photoData, let uiImage = UIImage(data: photoData) {
                PhotoZoomView(image: uiImage)
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var memberAvatar: some View {
        ZStack {
            Circle()
                .fill(Color.named(event.member?.avatarColor ?? "blue").opacity(0.2))
                .frame(width: 40, height: 40)
            if let name = event.member?.name, let first = name.first {
                Text(String(first))
                    .font(.headline)
                    .foregroundStyle(Color.named(event.member?.avatarColor ?? "blue"))
            } else {
                Image(systemName: event.type.systemImage)
                    .foregroundStyle(Color.named(event.member?.avatarColor ?? "blue"))
            }
        }
    }

    @ViewBuilder
    private var reactionMenu: some View {
        Button {
            reactWith("❤️")
        } label: {
            Label("Love", systemImage: "heart.fill")
        }
        Button {
            reactWith("👏")
        } label: {
            Label("Applaud", systemImage: "hands.clap.fill")
        }
        Button {
            reactWith("🔧")
        } label: {
            Label("Nice work", systemImage: "wrench.fill")
        }
        Button {
            reactWith("✅")
        } label: {
            Label("Noted", systemImage: "checkmark.circle.fill")
        }
    }

    private func reactWith(_ emoji: String) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            lastReaction = emoji
        }
        HapticService.swipeAction()
    }
}

/// Full screen photo viewer with pinch-to-zoom and pan.
struct PhotoZoomView: View {
    let image: UIImage
    @Environment(\.dismiss) private var dismiss
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    private let minScale: CGFloat = 1.0
    private let maxScale: CGFloat = 5.0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(scale)
                    .offset(offset)
                    .gesture(
                        SimultaneousGesture(magnifyGesture, panGesture(in: geo.size))
                    )
                    .onTapGesture(count: 2) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            if scale > 1 {
                                scale = 1
                                lastScale = 1
                                offset = .zero
                                lastOffset = .zero
                            } else {
                                scale = 2.5
                                lastScale = 2.5
                            }
                        }
                    }

                VStack {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.white.opacity(0.9))
                                .padding()
                        }
                        .accessibilityLabel("Close photo")
                    }
                    Spacer()
                }
            }
        }
    }

    private var magnifyGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let proposed = lastScale * value.magnification
                scale = min(max(proposed, minScale), maxScale)
            }
            .onEnded { _ in
                // Snap back if below 1x
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    scale = min(max(scale, minScale), maxScale)
                    if scale <= minScale {
                        offset = .zero
                        lastOffset = .zero
                    }
                }
                lastScale = scale
            }
    }

    private func panGesture(in viewSize: CGSize) -> some Gesture {
        DragGesture()
            .onChanged { value in
                guard scale > 1 else { return }
                offset = CGSize(
                    width: lastOffset.width + value.translation.width,
                    height: lastOffset.height + value.translation.height
                )
            }
            .onEnded { _ in
                // Clamp offset so image doesn't fly offscreen
                let maxX = max(0, (scale - 1) * viewSize.width / 2)
                let maxY = max(0, (scale - 1) * viewSize.height / 2)
                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                    offset.width = min(max(offset.width, -maxX), maxX)
                    offset.height = min(max(offset.height, -maxY), maxY)
                }
                lastOffset = offset
            }
    }
}
