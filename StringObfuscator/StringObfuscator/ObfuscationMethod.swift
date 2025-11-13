//
//  ObfuscationMethod.swift 
//  StringObfuscator
//

import Foundation

enum ObfuscationMethod: String, CaseIterable, Identifiable {
    case base64 = "Base64"
    case xor = "XOR Encryption"
    case caesar = "Caesar Cipher"
    case hex = "Hexadecimal"
    case rot13 = "ROT13"
    case reverse = "Reverse String"
    case aes256 = "AES-256"
    case customMap = "Custom Mapping"
    case unicode = "Unicode Escape"
    case binary = "Binary"
    
    var id: String { self.rawValue }
    
    var description: String {
        switch self {
        case .base64:
            return "Encodes string using Base64 encoding"
        case .xor:
            return "XOR encryption with custom key"
        case .caesar:
            return "Classic Caesar cipher with shift"
        case .hex:
            return "Converts to hexadecimal representation"
        case .rot13:
            return "ROT13 substitution cipher"
        case .reverse:
            return "Reverses the string characters"
        case .aes256:
            return "Military-grade AES-256 encryption"
        case .customMap:
            return "Custom character mapping obfuscation"
        case .unicode:
            return "Unicode escape sequence encoding"
        case .binary:
            return "Binary representation encoding"
        }
    }
    
    var icon: String {
        switch self {
        case .base64: return "textformat.123"
        case .xor: return "shield.lefthalf.filled"
        case .caesar: return "key"
        case .hex: return "number.square"
        case .rot13: return "arrow.triangle.2.circlepath"
        case .reverse: return "arrow.left.arrow.right"
        case .aes256: return "lock.fill"
        case .customMap: return "map.fill"
        case .unicode: return "character.cursor.ibeam"
        case .binary: return "01.circle"
        }
    }
    
    var requiresKey: Bool {
        switch self {
        case .xor, .aes256, .caesar:
            return true
        default:
            return false
        }
    }
}
