import SwiftUI
import PhotosUI
import CoreData

struct EntryEditorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    let date: Date
    let existingEntry: Entry?

    @StateObject private var speechService = SpeechService()

    @State private var rawInput = ""
    @State private var textBeforeRecording = ""
    @State private var generatedText = ""
    @State private var isGenerating = false
    @State private var errorMessage: String?
    @State private var showingError = false
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var existingImages: [(filename: String, image: UIImage)] = []
    @State private var newImages: [UIImage] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    inputSection
                    generateButton
                    if !generatedText.isEmpty {
                        generatedSection
                    }
                    photoSection
                }
                .padding()
            }
            .navigationTitle(date.formatted(.dateTime.month().day().year()))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", action: saveEntry)
                        .bold()
                        .disabled(rawInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && generatedText.isEmpty)
                }
            }
            .alert("Error", isPresented: $showingError, presenting: errorMessage) { _ in
                Button("OK") {}
            } message: { msg in
                Text(msg)
            }
            .onChange(of: pickerItems) { _ in loadNewPhotos() }
            .onChange(of: speechService.transcript) { newValue in
                guard !newValue.isEmpty else { return }
                let separator = textBeforeRecording.isEmpty ? "" : " "
                rawInput = textBeforeRecording + separator + newValue
            }
            .onChange(of: speechService.isRecording) { recording in
                if !recording {
                    // Recording stopped — rawInput already has the final combined text
                }
            }
            .task {
                await speechService.requestAuthorization()
                loadExistingEntry()
            }
        }
    }

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What's on your mind?")
                .font(.headline)

            TextEditor(text: $rawInput)
                .frame(minHeight: 120)
                .padding(8)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .disabled(speechService.isRecording)

            Button(action: toggleRecording) {
                HStack {
                    Image(systemName: speechService.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                        .font(.title3)
                    Text(speechService.isRecording ? "Stop Recording" : "Record Voice")
                }
                .foregroundStyle(speechService.isRecording ? .red : .accentColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            if speechService.isRecording {
                HStack(spacing: 4) {
                    Circle().fill(.red).frame(width: 6, height: 6)
                    Text("Listening…")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var generateButton: some View {
        Button(action: generateEntry) {
            Group {
                if isGenerating {
                    HStack {
                        ProgressView().tint(.white)
                        Text("Generating…")
                    }
                } else {
                    Text("Generate Entry")
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .disabled(rawInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isGenerating)
    }

    private var generatedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Diary Entry")
                .font(.headline)
            Text("You can edit the text below before saving.")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextEditor(text: $generatedText)
                .frame(minHeight: 200)
                .padding(8)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            PhotosPicker(selection: $pickerItems, matching: .images) {
                Label("Attach Photos", systemImage: "photo.on.rectangle.angled")
            }

            let allImages = existingImages.map(\.image) + newImages
            if !allImages.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(allImages.enumerated()), id: \.offset) { _, image in
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 88, height: 88)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
        }
    }

    private func toggleRecording() {
        if speechService.isRecording {
            speechService.stopRecording()
        } else {
            textBeforeRecording = rawInput
            do {
                try speechService.startRecording()
            } catch {
                errorMessage = "Could not start recording: \(error.localizedDescription)"
                showingError = true
            }
        }
    }

    private func generateEntry() {
        guard let apiKey = KeychainService.loadAPIKey(), !apiKey.isEmpty else {
            errorMessage = "No API key found. Please add your Anthropic API key in Settings."
            showingError = true
            return
        }
        isGenerating = true
        Task {
            do {
                generatedText = try await LLMService.generateEntry(from: rawInput, apiKey: apiKey)
            } catch {
                errorMessage = error.localizedDescription
                showingError = true
            }
            isGenerating = false
        }
    }

    private func saveEntry() {
        let entry = resolveEntry()
        entry.id = entry.id ?? UUID()
        entry.date = Calendar.current.startOfDay(for: date)
        entry.rawInput = rawInput
        entry.generatedText = generatedText.isEmpty ? nil : generatedText
        entry.userEditedText = generatedText.isEmpty ? rawInput : generatedText
        entry.createdAt = entry.createdAt ?? Date()
        entry.updatedAt = Date()

        for image in newImages {
            guard let filename = PhotoService.save(image) else { continue }
            let photo = Photo(context: viewContext)
            photo.id = UUID()
            photo.localFilePath = filename
            photo.takenAt = Date()
            photo.entry = entry
        }

        try? viewContext.save()
        dismiss()
    }

    private func resolveEntry() -> Entry {
        if let existing = existingEntry { return existing }
        let request = Entry.fetchRequest()
        let start = Calendar.current.startOfDay(for: date)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start)!
        request.predicate = NSPredicate(format: "date >= %@ AND date < %@", start as CVarArg, end as CVarArg)
        if let found = try? viewContext.fetch(request).first { return found }
        return Entry(context: viewContext)
    }

    private func loadNewPhotos() {
        Task {
            var loaded: [UIImage] = []
            for item in pickerItems {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    loaded.append(image)
                }
            }
            newImages = loaded
        }
    }

    private func loadExistingEntry() {
        guard let entry = existingEntry else { return }
        rawInput = entry.rawInput ?? ""
        generatedText = entry.userEditedText ?? entry.generatedText ?? ""
        if let photos = entry.photos as? Set<Photo> {
            existingImages = photos.compactMap { photo in
                guard let filename = photo.localFilePath,
                      let image = PhotoService.load(filename) else { return nil }
                return (filename: filename, image: image)
            }
        }
    }
}
