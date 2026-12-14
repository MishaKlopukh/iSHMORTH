import SwiftUI

struct DocWord: Identifiable, Equatable {
    let id: String
    let name: String
    let vocab: String
    let stackEffect: String?
    let summary: String
    let isImmediate: Bool
}

struct DocVocab: Identifiable, Equatable {
    let id: String
    let name: String
    let words: [DocWord]
}

struct DocsSheet: View {
    @ObservedObject var session: ShmorthSession
    var onInsertWord: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var vocabs: [DocVocab] = []
    @State private var selectedVocab: String?
    @State private var searchText = ""

    private var filteredVocabs: [DocVocab] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return vocabs.compactMap { vocab in
            if let selectedVocab, vocab.name != selectedVocab {
                return nil
            }
            guard !query.isEmpty else { return vocab }
            if vocab.name.lowercased().contains(query) {
                return vocab
            }
            let matching = vocab.words.filter { word in
                word.name.lowercased().contains(query)
                    || word.summary.lowercased().contains(query)
                    || (word.stackEffect?.lowercased().contains(query) ?? false)
            }
            guard !matching.isEmpty else { return nil }
            return DocVocab(id: vocab.id, name: vocab.name, words: matching)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                vocabFilterBar
                Divider()
                if filteredVocabs.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("No matching words")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredVocabs) { vocab in
                            Section {
                                ForEach(vocab.words) { word in
                                    Button {
                                        onInsertWord(word.name)
                                        dismiss()
                                    } label: {
                                        DocWordRow(word: word)
                                    }
                                    .buttonStyle(.plain)
                                    .contextMenu {
                                        Button {
                                            onInsertWord(word.name)
                                            dismiss()
                                        } label: {
                                            Label("Insert Word", systemImage: "arrow.uturn.left")
                                        }
                                        Button {
                                            UIPasteboard.general.string = word.name
                                        } label: {
                                            Label("Copy Name", systemImage: "doc.on.doc")
                                        }
                                    }
                                }
                            } header: {
                                HStack {
                                    Text(vocab.name)
                                        .font(.system(.caption, design: .monospaced).weight(.semibold))
                                    Spacer()
                                    Text("\(vocab.words.count)")
                                        .font(.system(.caption2, design: .monospaced))
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Dictionary")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search words or docs")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                vocabs = session.loadDocumentation()
            }
        }
    }

    private var vocabFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                filterChip(title: "ALL", isSelected: selectedVocab == nil) {
                    selectedVocab = nil
                }
                ForEach(vocabs) { vocab in
                    filterChip(title: vocab.name, isSelected: selectedVocab == vocab.name) {
                        selectedVocab = selectedVocab == vocab.name ? nil : vocab.name
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(.caption2, design: .monospaced).weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(isSelected ? Color.accentColor : Color.secondary.opacity(0.14))
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct DocWordRow: View {
    let word: DocWord

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(word.name)
                    .font(.system(.callout, design: .monospaced).weight(.semibold))
                    .foregroundColor(.primary)

                if word.isImmediate {
                    Text("IMM")
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                }

                if let stackEffect = word.stackEffect {
                    Text(stackEffect)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.accentColor)
                }
            }

            Text(word.summary)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
    }
}
