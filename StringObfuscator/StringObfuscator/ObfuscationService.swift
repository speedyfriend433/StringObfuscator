//
//  ObfuscationService.swift
//  StringObfuscator
//

import Foundation

class ObfuscationService {
    static let shared = ObfuscationService()
    
    private init() {}
    
    // MARK: - Main Obfuscation Methods
    func obfuscate(_ input: String,
                   method: ObfuscationMethod,
                   key: String? = nil,
                   shift: Int = 13) throws -> String {
        switch method {
        case .base64:
            return try ObfuscationEngine.base64Encode(input)
        case .xor:
            guard let key = key else { throw ObfuscationError.invalidKey }
            return try ObfuscationEngine.xorEncrypt(input, key: key)
        case .caesar:
            return try ObfuscationEngine.caesarEncrypt(input, shift: shift)
        case .hex:
            return try ObfuscationEngine.hexEncode(input)
        case .rot13:
            return try ObfuscationEngine.rot13(input)
        case .reverse:
            return try ObfuscationEngine.reverse(input)
        case .aes256:
            guard let key = key else { throw ObfuscationError.invalidKey }
            return try ObfuscationEngine.aes256Encrypt(input, key: key)
        case .customMap:
            return try ObfuscationEngine.customMapEncode(input)
        case .unicode:
            return try ObfuscationEngine.unicodeEncode(input)
        case .binary:
            return try ObfuscationEngine.binaryEncode(input)
        }
    }
    
    func deobfuscate(_ input: String,
                     method: ObfuscationMethod,
                     key: String? = nil,
                     shift: Int = 13) throws -> String {
        switch method {
        case .base64:
            return try ObfuscationEngine.base64Decode(input)
        case .xor:
            guard let key = key else { throw ObfuscationError.invalidKey }
            return try ObfuscationEngine.xorDecrypt(input, key: key)
        case .caesar:
            return try ObfuscationEngine.caesarDecrypt(input, shift: shift)
        case .hex:
            return try ObfuscationEngine.hexDecode(input)
        case .rot13:
            return try ObfuscationEngine.rot13(input)
        case .reverse:
            return try ObfuscationEngine.reverse(input)
        case .aes256:
            guard let key = key else { throw ObfuscationError.invalidKey }
            return try ObfuscationEngine.aes256Decrypt(input, key: key)
        case .customMap:
            return try ObfuscationEngine.customMapDecode(input)
        case .unicode:
            return try ObfuscationEngine.unicodeDecode(input)
        case .binary:
            return try ObfuscationEngine.binaryDecode(input)
        }
    }
    
    // MARK: - Batch Processing
    func batchObfuscate(_ inputs: [String],
                       method: ObfuscationMethod,
                       key: String? = nil) -> [Result<String, Error>] {
        return inputs.map { input in
            Result { try obfuscate(input, method: method, key: key) }
        }
    }
    
    // MARK: - Random Key Generation
    func generateRandomKey(length: Int = 32) -> String {
        let characters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*"
        return String((0..<length).map { _ in characters.randomElement()! })
    }
}
