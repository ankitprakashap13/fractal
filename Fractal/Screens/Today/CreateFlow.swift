import SwiftUI

/// Full-screen post maker: AI-picked photos from today, each with its own note.
struct CreateFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    @State private var photos: [SuggestedPhoto] = Sample.todaysPhotos
    @State private var editing: SuggestedPhoto?
    @State private var format = 0
    @State private var caption = "golden hour, good boy, no notes"
    @State private var posted = false

    private let formats = ["Story", "Reel", "Pair"]

    var body: some View {
        ZStack {
            OrbBackground(variant: 1)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        IconButton(systemName: "xmark", label: "Close", size: 40) { dismiss() }
                        Spacer()
                        Text("New post").font(.fx(16, .bold)).foregroundStyle(FX.ink)
                        Spacer()
                        IconButton(systemName: "arrow.counterclockwise", label: "Bring back all suggestions", size: 40) {
                            withAnimation(.snappy) { photos = Sample.todaysPhotos }
                        }
                    }

                    HStack {
                        AILabel(text: "Picked from today · \(photos.count)")
                        Spacer()
                        if !photos.isEmpty {
                            Button("Dismiss all") {
                                withAnimation(.snappy) { photos.removeAll() }
                            }
                            .font(.fx(13, .semibold)).foregroundStyle(FX.muted)
                        }
                    }

                    if photos.isEmpty {
                        emptyState
                    } else {
                        photoGrid
                    }

                    formatPicker
                    captionCard
                    Color.clear.frame(height: 90)
                }
                .screenPadding()
                .padding(.top, 8)
            }
            .scrollIndicators(.hidden)

            VStack {
                Spacer()
                HStack(spacing: 12) {
                    HStack(spacing: 6) {
                        Image(systemName: "person.2.fill").font(.system(size: 12))
                        Text("Close friends").font(.fx(13, .semibold))
                    }
                    .foregroundStyle(FX.ink)
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .glassCapsule(tint: .white.opacity(0.6))
                    Spacer()
                    IconButton(systemName: "paperplane.fill", label: "Post", style: .primary, size: 58) {
                        post()
                    }
                    .disabled(photos.isEmpty)
                    .opacity(photos.isEmpty ? 0.4 : 1)
                }
                .screenPadding()
                .padding(.bottom, 8)
            }

            if posted {
                postedOverlay
            }
        }
        .sheet(item: $editing) { photo in
            CreateEditView(photo: photo) { replacement in
                if let replacement, let i = photos.firstIndex(of: photo) {
                    photos[i] = replacement
                } else if replacement == nil {
                    photos.removeAll { $0 == photo }
                }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }

    private var photoGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                PhotoTile(photo: photo, isLead: index == 0) {
                    editing = photo
                } onRemove: {
                    withAnimation(.snappy) { photos.removeAll { $0 == photo } }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "photo.stack").font(.system(size: 30)).foregroundStyle(FX.violet)
            Text("Nothing picked").font(.fx(17, .bold)).foregroundStyle(FX.ink)
            Text("Bring the suggestions back, or add from your library.")
                .font(.fx(13)).foregroundStyle(FX.muted).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .glass(24)
    }

    private var formatPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Post it as")
            HStack(spacing: 8) {
                ForEach(formats.indices, id: \.self) { i in
                    Button { format = i } label: { Pill(text: formats[i], on: format == i) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private var captionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                AILabel(text: "Caption idea")
                Spacer()
                IconButton(systemName: "arrow.triangle.2.circlepath", label: "Another caption", style: .soft, size: 32) {
                    let ideas = ["golden hour, good boy, no notes", "Bruno approved this sunset", "the walk that fixed the week"]
                    caption = ideas[((ideas.firstIndex(of: caption) ?? 0) + 1) % ideas.count]
                }
            }
            TextField("Write a caption", text: $caption, axis: .vertical)
                .font(.fx(16, .medium))
                .foregroundStyle(FX.ink)
        }
        .padding(14)
        .glass(20, tint: FX.peach.opacity(0.14))
    }

    private var postedOverlay: some View {
        ZStack {
            Color.black.opacity(0.15).ignoresSafeArea()
            VStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill").font(.system(size: 48)).foregroundStyle(FX.green)
                Text("Posted").font(.fx(22, .bold)).foregroundStyle(FX.ink)
                Text("Your AI will suggest more as your day goes on.")
                    .font(.fx(13)).foregroundStyle(FX.muted)
            }
            .padding(28)
            .glass(28, tint: .white.opacity(0.75))
        }
        .transition(.opacity)
    }

    private func post() {
        withAnimation(.snappy) { posted = true }
        model.hasPostedToday = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            dismiss()
        }
    }
}

private struct PhotoTile: View {
    var photo: SuggestedPhoto
    var isLead: Bool
    var onEdit: () -> Void
    var onRemove: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onEdit) {
                PhotoScene(scene: photo.scene)
                    .frame(height: isLead ? 210 : 170)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(.white, lineWidth: 3))
                    .overlay(alignment: .bottomLeading) {
                        AITag(text: photo.note).padding(8)
                    }
                    .shadow(color: FX.ink.opacity(0.14), radius: 10, y: 8)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Edit photo: \(photo.note)")

            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(FX.ink)
                    .frame(width: 26, height: 26)
                    .background(.white.opacity(0.85), in: Circle())
            }
            .buttonStyle(.plain)
            .padding(8)
            .accessibilityLabel("Remove photo")
        }
    }
}

// MARK: - Replace or remove a suggested photo

struct CreateEditView: View {
    @Environment(\.dismiss) private var dismiss
    var photo: SuggestedPhoto
    /// nil = removed; otherwise the replacement.
    var onDone: (SuggestedPhoto?) -> Void

    @State private var current: PhotoKind

    init(photo: SuggestedPhoto, onDone: @escaping (SuggestedPhoto?) -> Void) {
        self.photo = photo
        self.onDone = onDone
        _current = State(initialValue: photo.scene)
    }

    var body: some View {
        ZStack {
            OrbBackground(variant: 2)
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    IconButton(systemName: "xmark", label: "Cancel", size: 40) { dismiss() }
                    Spacer()
                    Text("Edit photo").font(.fx(16, .bold)).foregroundStyle(FX.ink)
                    Spacer()
                    IconButton(systemName: "checkmark", label: "Done", style: .primary, size: 40) {
                        onDone(SuggestedPhoto(id: photo.id, scene: current, note: current == photo.scene ? photo.note : "Your pick"))
                        dismiss()
                    }
                }

                PhotoScene(scene: current)
                    .frame(height: 330)
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(.white, lineWidth: 3))
                    .shadow(color: FX.ink.opacity(0.16), radius: 14, y: 10)
                    .animation(.snappy, value: current)

                HStack(spacing: 12) {
                    IconButton(systemName: "crop", label: "Crop", size: 46)
                    IconButton(systemName: "slider.horizontal.3", label: "Adjust", size: 46)
                    IconButton(systemName: "photo.on.rectangle", label: "Pick from library", size: 46)
                    Spacer()
                    IconButton(systemName: "trash", label: "Remove from post", style: .soft, size: 46) {
                        onDone(nil)
                        dismiss()
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    AILabel(text: "Replace with")
                    ScrollView(.horizontal) {
                        HStack(spacing: 10) {
                            ForEach([photo.scene] + Sample.rollAlternatives.filter { $0 != photo.scene }, id: \.self) { kind in
                                Button { current = kind } label: {
                                    Thumb(scene: kind, size: 74, radius: 16)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                .stroke(current == kind ? FX.violet : .clear, lineWidth: 3)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(4)
                    }
                    .scrollIndicators(.hidden)
                    Text("Also from today, similar mood").font(.fx(12)).foregroundStyle(FX.muted)
                }
                .padding(14)
                .glass(22)

                Spacer()
            }
            .screenPadding()
            .padding(.top, 16)
        }
    }
}
