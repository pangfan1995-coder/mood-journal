import SwiftUI
import CoreData

struct EntryDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    let entry: Entry

    @State private var showingEditor = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(displayText)
                        .font(.body)
                        .lineSpacing(5)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if let photos = entry.photos as? Set<Photo>, !photos.isEmpty {
                        let sorted = photos.sorted { ($0.takenAt ?? .distantPast) < ($1.takenAt ?? .distantPast) }
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(sorted) { photo in
                                    if let filename = photo.localFilePath,
                                       let image = PhotoService.load(filename) {
                                        Image(uiImage: image)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 120, height: 120)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(entry.date?.formatted(.dateTime.month().day().year()) ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit") { showingEditor = true }
                }
            }
            .sheet(isPresented: $showingEditor) {
                EntryEditorView(date: entry.date ?? Date(), existingEntry: entry)
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }

    private var displayText: String {
        entry.userEditedText ?? entry.generatedText ?? entry.rawInput ?? ""
    }
}
