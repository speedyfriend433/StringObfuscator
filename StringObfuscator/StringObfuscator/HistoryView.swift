//
//  HistoryView.swift 
//  StringObfuscator
//

import SwiftUI

struct HistoryView: View {
    @ObservedObject var historyManager: HistoryManager
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    
    var filteredHistory: [ObfuscationResult] {
        searchText.isEmpty ? historyManager.history : historyManager.searchHistory(query: searchText)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                ThemeManager.Colors.background.ignoresSafeArea()
                
                if filteredHistory.isEmpty {
                    emptyState
                } else {
                    historyList
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search history...")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Text("Done")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(ThemeManager.Colors.accent)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { historyManager.clearHistory() }) {
                        Image(systemName: "trash")
                            .foregroundColor(ThemeManager.Colors.accent)
                    }
                    .disabled(historyManager.history.isEmpty)
                }
            }
        }
        .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(ThemeManager.Colors.secondaryText)
            
            Text("No History")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(ThemeManager.Colors.primaryText)
            
            Text("Your operations will appear here")
                .font(.system(size: 14))
                .foregroundColor(ThemeManager.Colors.secondaryText)
        }
    }
    
    private var historyList: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(filteredHistory) { result in
                    HistoryCard(result: result) {
                        withAnimation {
                            historyManager.deleteResult(result)
                        }
                    }
                }
            }
            .padding()
        }
    }
}

struct HistoryCard: View {
    let result: ObfuscationResult
    let onDelete: () -> Void
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if let method = ObfuscationMethod.allCases.first(where: { $0.rawValue == result.method }) {
                    Image(systemName: method.icon)
                        .font(.system(size: 16))
                        .foregroundColor(ThemeManager.Colors.accent)
                        .frame(width: 24)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(result.method)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(ThemeManager.Colors.primaryText)
                    
                    Text(result.formattedTimestamp)
                        .font(.system(size: 11))
                        .foregroundColor(ThemeManager.Colors.secondaryText)
                }
                
                Spacer()
                
                Button(action: { withAnimation(.spring()) { isExpanded.toggle() }}) {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(ThemeManager.Colors.secondaryText)
                }
            }
            
            if isExpanded {
                Divider()
                    .background(ThemeManager.Colors.border)
                
                VStack(alignment: .leading, spacing: 10) {
                    ContentBlock(label: "ORIGINAL", content: result.originalText)
                    ContentBlock(label: "RESULT", content: result.obfuscatedText)
                }
            }
        }
        .padding(14)
        .background(ThemeManager.Colors.secondaryBackground)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(ThemeManager.Colors.border, lineWidth: 1)
        )
        .contextMenu {
            Button(action: {
                UIPasteboard.general.string = result.obfuscatedText
            }) {
                Label("Copy Result", systemImage: "doc.on.doc")
            }
            
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

struct ContentBlock: View {
    let label: String
    let content: String
    @State private var showCopied = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
                    .tracking(0.5)
                
                Spacer()
                
                Button(action: {
                    UIPasteboard.general.string = content
                    showCopied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        showCopied = false
                    }
                }) {
                    Image(systemName: showCopied ? "checkmark" : "doc.on.doc")
                        .font(.system(size: 11))
                        .foregroundColor(showCopied ? ThemeManager.Colors.accent : ThemeManager.Colors.secondaryText)
                }
            }
            
            Text(content)
                .font(.system(size: 13, design: .monospaced))
                .foregroundColor(ThemeManager.Colors.primaryText)
                .lineLimit(3)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ThemeManager.Colors.tertiaryBackground)
                .cornerRadius(6)
        }
    }
}
