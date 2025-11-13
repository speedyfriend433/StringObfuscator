//
//  AnalyticsManager.swift
//  StringObfuscator
//

import Foundation
import Combine

struct AnalyticsData: Codable {
    var totalOperations: Int = 0
    var encryptionCount: Int = 0
    var decryptionCount: Int = 0
    var methodUsage: [String: Int] = [:]
    var dailyUsage: [String: Int] = [:]
    var averageProcessingTime: Double = 0
    var totalCharactersProcessed: Int = 0
    
    mutating func recordOperation(method: ObfuscationMethod,
                                 isEncryption: Bool,
                                 characterCount: Int,
                                 processingTime: Double) {
        totalOperations += 1
        
        if isEncryption {
            encryptionCount += 1
        } else {
            decryptionCount += 1
        }
        
        methodUsage[method.rawValue, default: 0] += 1
        totalCharactersProcessed += characterCount
        
        let dateKey = DateFormatter.analyticsDateFormatter.string(from: Date())
        dailyUsage[dateKey, default: 0] += 1
        
        averageProcessingTime = ((averageProcessingTime * Double(totalOperations - 1)) + processingTime) / Double(totalOperations)
    }
    
    var mostUsedMethod: String {
        methodUsage.max(by: { $0.value < $1.value })?.key ?? "None"
    }
    
    var last7DaysUsage: [(date: String, count: Int)] {
        let calendar = Calendar.current
        let today = Date()
        
        return (0..<7).compactMap { dayOffset in
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else { return nil }
            let dateKey = DateFormatter.analyticsDateFormatter.string(from: date)
            let count = dailyUsage[dateKey] ?? 0
            return (dateKey, count)
        }.reversed()
    }
}

class AnalyticsManager: ObservableObject {
    @Published var analytics = AnalyticsData()
    
    private let userDefaults = UserDefaults.standard
    private let analyticsKey = "app_analytics"
    
    init() {
        loadAnalytics()
    }
    
    func recordOperation(method: ObfuscationMethod,
                        isEncryption: Bool,
                        characterCount: Int,
                        processingTime: Double) {
        analytics.recordOperation(method: method,
                                 isEncryption: isEncryption,
                                 characterCount: characterCount,
                                 processingTime: processingTime)
        saveAnalytics()
    }
    
    func resetAnalytics() {
        analytics = AnalyticsData()
        saveAnalytics()
    }
    
    private func saveAnalytics() {
        if let encoded = try? JSONEncoder().encode(analytics) {
            userDefaults.set(encoded, forKey: analyticsKey)
        }
    }
    
    private func loadAnalytics() {
        if let data = userDefaults.data(forKey: analyticsKey),
           let decoded = try? JSONDecoder().decode(AnalyticsData.self, from: data) {
            analytics = decoded
        }
    }
}

extension DateFormatter {
    static let analyticsDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
