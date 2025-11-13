//
//  FileManager+Extension.swift
//  StringObfuscator
//

import Foundation
import UniformTypeIdentifiers

class FileManagerService {
    static let shared = FileManagerService()
    
    private init() {}
    
    // MARK: - Import
    func importTextFile(from url: URL) throws -> String {
        guard url.startAccessingSecurityScopedResource() else {
            throw FileError.accessDenied
        }
        defer { url.stopAccessingSecurityScopedResource() }
        
        let data = try Data(contentsOf: url)
        guard let content = String(data: data, encoding: .utf8) else {
            throw FileError.invalidFormat
        }
        return content
    }
    
    func importCSV(from url: URL) throws -> [String] {
        let content = try importTextFile(from: url)
        return content.components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }
    
    // MARK: - Export
    func exportToText(_ content: String, filename: String) throws -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsPath.appendingPathComponent("\(filename).txt")
        try content.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
    
    func exportToJSON(_ results: [ObfuscationResult], filename: String) throws -> URL {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        
        let data = try encoder.encode(results)
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsPath.appendingPathComponent("\(filename).json")
        try data.write(to: fileURL)
        return fileURL
    }
    
    func exportToCSV(_ results: [ObfuscationResult], filename: String) throws -> URL {
        var csv = "Timestamp,Method,Original,Obfuscated,Type\n"
        
        for result in results {
            let timestamp = ISO8601DateFormatter().string(from: result.timestamp)
            let type = result.isEncryption ? "Encryption" : "Decryption"
            let original = result.originalText.replacingOccurrences(of: "\"", with: "\"\"")
            let obfuscated = result.obfuscatedText.replacingOccurrences(of: "\"", with: "\"\"")
            
            csv += "\"\(timestamp)\",\"\(result.method)\",\"\(original)\",\"\(obfuscated)\",\"\(type)\"\n"
        }
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsPath.appendingPathComponent("\(filename).csv")
        try csv.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
}

enum FileError: LocalizedError {
    case accessDenied
    case invalidFormat
    case exportFailed
    
    var errorDescription: String? {
        switch self {
        case .accessDenied: return "Access to file denied"
        case .invalidFormat: return "Invalid file format"
        case .exportFailed: return "Export failed"
        }
    }
}
