//
//  ObfuscationError.swift
//  StringObfuscator
//

import Foundation

enum ObfuscationError: LocalizedError {
    case emptyInput
    case invalidKey
    case encryptionFailed
    case decryptionFailed
    case invalidInput
    case keyGenerationFailed
    case unsupportedMethod
    
    var errorDescription: String? {
        switch self {
        case .emptyInput:
            return "Input string cannot be empty"
        case .invalidKey:
            return "Invalid encryption key provided"
        case .encryptionFailed:
            return "Encryption process failed"
        case .decryptionFailed:
            return "Decryption process failed"
        case .invalidInput:
            return "Invalid input format"
        case .keyGenerationFailed:
            return "Failed to generate encryption key"
        case .unsupportedMethod:
            return "Obfuscation method not supported"
        }
    }
}
