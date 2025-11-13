//
//  HistoryManager.swift
//  StringObfuscator
//

import Foundation
import Combine

class HistoryManager: ObservableObject {
    @Published var history: [ObfuscationResult] = []
    
    private let userDefaults = UserDefaults.standard
    private let historyKey = "obfuscation_history"
    private let maxHistoryItems = 100
    
    init() {
        loadHistory()
    }
    
    func addResult(_ result: ObfuscationResult) {
        history.insert(result, at: 0)
        
        // Keep only the most recent items
        if history.count > maxHistoryItems {
            history = Array(history.prefix(maxHistoryItems))
        }
        
        saveHistory()
    }
    
    func deleteResult(_ result: ObfuscationResult) {
        history.removeAll { $0.id == result.id }
        saveHistory()
    }
    
    func clearHistory() {
        history.removeAll()
        saveHistory()
    }
    
    private func saveHistory() {
        if let encoded = try? JSONEncoder().encode(history) {
            userDefaults.set(encoded, forKey: historyKey)
        }
    }
    
    private func loadHistory() {
        if let data = userDefaults.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([ObfuscationResult].self, from: data) {
            history = decoded
        }
    }
    
    func searchHistory(query: String) -> [ObfuscationResult] {
        guard !query.isEmpty else { return history }
        
        return history.filter { result in
            result.originalText.localizedCaseInsensitiveContains(query) ||
            result.obfuscatedText.localizedCaseInsensitiveContains(query) ||
            result.method.localizedCaseInsensitiveContains(query)
        }
    }
    
    func filterByMethod(_ method: ObfuscationMethod) -> [ObfuscationResult] {
        return history.filter { $0.method == method.rawValue }
    }
}
