//
//  HistoryView.swift
//  StringObfuscator
//

import SwiftUI

struct HistoryView: View {
    @ObservedObject var historyManager: HistoryManager
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var selectedFilter: ObfuscationMethod?
    
    var filteredHistory: [ObfuscationResult] {
        var results = historyManager.history
        
        if !searchText.isEmpty {
            results = historyManager.searchHistory(query: searchText)
        }
        
        if let filter = selectedFilter {
            results = results.filter { $0.method == filter.rawValue }
        }
        
        return results
    }
    
    var body: some View {
        NavigationView {
            List {
                if !filteredHistory.isEmpty {
                    ForEach(filteredHistory) { result in
                        HistoryRowView(result: result)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    withAnimation {
                                        historyManager.deleteResult(result)
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                } else {
                    ContentUnavailableView(
                        "No History",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Your obfuscation history will appear here")
                    )
                }
            }
            .searchable(text: $searchText, prompt: "Search history")
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(role: .destructive, action: {
                            historyManager.clearHistory()
                        }) {
                            Label("Clear All", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
    }
}

struct HistoryRowView: View {
    let result: ObfuscationResult
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: ObfuscationMethod.allCases.first(where: { $0.rawValue == result.method })?.icon ?? "doc.text")
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.method)
                        .font(.headline)
                    Text(result.formattedTimestamp)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundColor(.secondary)
            }
            
            if isExpanded {
                Divider()
                
                VStack(alignment: .leading, spacing: 12) {
                    DetailRow(
                        title: "Original",
                        content: result.originalText,
                        icon: "doc.plaintext"
                    )
                    
                    DetailRow(
                        title: "Obfuscated",
                        content: result.obfuscatedText,
                        icon: "lock.doc"
                    )
                }
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring()) {
                isExpanded.toggle()
            }
        }
    }
}

struct DetailRow: View {
    let title: String
    let content: String
    let icon: String
    @State private var showCopied = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button(action: {
                    UIPasteboard.general.string = content
                    showCopied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        showCopied = false
                    }
                }) {
                    Image(systemName: showCopied ? "checkmark" : "doc.on.doc")
                        .foregroundColor(showCopied ? .green : .blue)
                }
                .buttonStyle(.plain)
            }
            
            Text(content)
                .font(.system(.body, design: .monospaced))
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(6)
                .lineLimit(3)
        }
    }
}
