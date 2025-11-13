//
//  MultiLayerObfuscation.swift
//  StringObfuscator
//

import Foundation

struct ObfuscationLayer: Identifiable, Codable {
    let id: UUID
    var method: String
    var key: String?
    var shift: Int?
    var order: Int
    
    init(id: UUID = UUID(),
         method: ObfuscationMethod,
         key: String? = nil,
         shift: Int? = nil,
         order: Int = 0) {
        self.id = id
        self.method = method.rawValue
        self.key = key
        self.shift = shift
        self.order = order
    }
}

struct MultiLayerTemplate: Identifiable, Codable {
    let id: UUID
    var name: String
    var layers: [ObfuscationLayer]
    var createdAt: Date
    
    init(id: UUID = UUID(), name: String, layers: [ObfuscationLayer], createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.layers = layers.sorted { $0.order < $1.order }
        self.createdAt = createdAt
    }
}

class MultiLayerObfuscationService {
    static let shared = MultiLayerObfuscationService()
    private let service = ObfuscationService.shared
    
    private init() {}
    
    func applyLayers(_ input: String, layers: [ObfuscationLayer]) throws -> String {
        var result = input
        let sortedLayers = layers.sorted { $0.order < $1.order }
        
        for layer in sortedLayers {
            guard let method = ObfuscationMethod.allCases.first(where: { $0.rawValue == layer.method }) else {
                throw ObfuscationError.unsupportedMethod
            }
            
            result = try service.obfuscate(result,
                                          method: method,
                                          key: layer.key,
                                          shift: layer.shift ?? 13)
        }
        
        return result
    }
    
    func removeLayers(_ input: String, layers: [ObfuscationLayer]) throws -> String {
        var result = input
        let reversedLayers = layers.sorted { $0.order > $1.order }
        
        for layer in reversedLayers {
            guard let method = ObfuscationMethod.allCases.first(where: { $0.rawValue == layer.method }) else {
                throw ObfuscationError.unsupportedMethod
            }
            
            result = try service.deobfuscate(result,
                                            method: method,
                                            key: layer.key,
                                            shift: layer.shift ?? 13)
        }
        
        return result
    }
}
