//
//  ObfuscationResult.swift
//  StringObfuscator
//

import Foundation

struct ObfuscationResult: Identifiable, Codable {
    let id: UUID
    let originalText: String
    let obfuscatedText: String
    let method: String
    let timestamp: Date
    let isEncryption: Bool
    
    init(id: UUID = UUID(),
         originalText: String,
         obfuscatedText: String,
         method: ObfuscationMethod,
         timestamp: Date = Date(),
         isEncryption: Bool = true) {
        self.id = id
        self.originalText = originalText
        self.obfuscatedText = obfuscatedText
        self.method = method.rawValue
        self.timestamp = timestamp
        self.isEncryption = isEncryption
    }
    
    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}
