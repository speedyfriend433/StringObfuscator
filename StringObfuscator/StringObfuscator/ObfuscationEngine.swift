//
//  ObfuscationEngine.swift
//  StringObfuscator
//

import Foundation
import CryptoKit
import CommonCrypto

class ObfuscationEngine {
    
    // MARK: - Base64
    static func base64Encode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        guard let data = input.data(using: .utf8) else {
            throw ObfuscationError.invalidInput
        }
        return data.base64EncodedString()
    }
    
    static func base64Decode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        guard let data = Data(base64Encoded: input),
              let decoded = String(data: data, encoding: .utf8) else {
            throw ObfuscationError.decryptionFailed
        }
        return decoded
    }
    
    // MARK: - XOR Encryption
    static func xorEncrypt(_ input: String, key: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        guard !key.isEmpty else { throw ObfuscationError.invalidKey }
        
        let inputBytes = Array(input.utf8)
        let keyBytes = Array(key.utf8)
        
        let encrypted = inputBytes.enumerated().map { index, byte in
            byte ^ keyBytes[index % keyBytes.count]
        }
        
        return Data(encrypted).base64EncodedString()
    }
    
    static func xorDecrypt(_ input: String, key: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        guard !key.isEmpty else { throw ObfuscationError.invalidKey }
        guard let data = Data(base64Encoded: input) else {
            throw ObfuscationError.decryptionFailed
        }
        
        let inputBytes = Array(data)
        let keyBytes = Array(key.utf8)
        
        let decrypted = inputBytes.enumerated().map { index, byte in
            byte ^ keyBytes[index % keyBytes.count]
        }
        
        guard let result = String(bytes: decrypted, encoding: .utf8) else {
            throw ObfuscationError.decryptionFailed
        }
        return result
    }
    
    // MARK: - Caesar Cipher
    static func caesarEncrypt(_ input: String, shift: Int = 13) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        
        return String(input.map { char in
            guard char.isLetter else { return char }
            let base = char.isUppercase ? Unicode.Scalar("A").value : Unicode.Scalar("a").value
            let shifted = (Int(char.unicodeScalars.first!.value) - Int(base) + shift) % 26
            return Character(UnicodeScalar(base + UInt32(shifted))!)
        })
    }
    
    static func caesarDecrypt(_ input: String, shift: Int = 13) throws -> String {
        return try caesarEncrypt(input, shift: 26 - shift)
    }
    
    // MARK: - Hexadecimal
    static func hexEncode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        guard let data = input.data(using: .utf8) else {
            throw ObfuscationError.invalidInput
        }
        return data.map { String(format: "%02x", $0) }.joined()
    }
    
    static func hexDecode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        guard input.count % 2 == 0 else { throw ObfuscationError.invalidInput }
        
        var data = Data()
        var index = input.startIndex
        
        while index < input.endIndex {
            let nextIndex = input.index(index, offsetBy: 2)
            let byteString = input[index..<nextIndex]
            guard let byte = UInt8(byteString, radix: 16) else {
                throw ObfuscationError.decryptionFailed
            }
            data.append(byte)
            index = nextIndex
        }
        
        guard let result = String(data: data, encoding: .utf8) else {
            throw ObfuscationError.decryptionFailed
        }
        return result
    }
    
    // MARK: - ROT13
    static func rot13(_ input: String) throws -> String {
        return try caesarEncrypt(input, shift: 13)
    }
    
    // MARK: - Reverse
    static func reverse(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        return String(input.reversed())
    }
    
    // MARK: - AES-256
    static func aes256Encrypt(_ input: String, key: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        guard !key.isEmpty else { throw ObfuscationError.invalidKey }
        
        let keyData = key.data(using: .utf8)!
        let hash = SHA256.hash(data: keyData)
        let symmetricKey = SymmetricKey(data: hash)
        
        guard let inputData = input.data(using: .utf8) else {
            throw ObfuscationError.invalidInput
        }
        
        do {
            let sealed = try AES.GCM.seal(inputData, using: symmetricKey)
            guard let combined = sealed.combined else {
                throw ObfuscationError.encryptionFailed
            }
            return combined.base64EncodedString()
        } catch {
            throw ObfuscationError.encryptionFailed
        }
    }
    
    static func aes256Decrypt(_ input: String, key: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        guard !key.isEmpty else { throw ObfuscationError.invalidKey }
        
        let keyData = key.data(using: .utf8)!
        let hash = SHA256.hash(data: keyData)
        let symmetricKey = SymmetricKey(data: hash)
        
        guard let combinedData = Data(base64Encoded: input) else {
            throw ObfuscationError.decryptionFailed
        }
        
        do {
            let sealedBox = try AES.GCM.SealedBox(combined: combinedData)
            let decryptedData = try AES.GCM.open(sealedBox, using: symmetricKey)
            guard let result = String(data: decryptedData, encoding: .utf8) else {
                throw ObfuscationError.decryptionFailed
            }
            return result
        } catch {
            throw ObfuscationError.decryptionFailed
        }
    }
    
    // MARK: - Custom Mapping
    static func customMapEncode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        
        let mapping: [Character: Character] = [
            "a": "q", "b": "w", "c": "e", "d": "r", "e": "t",
            "f": "y", "g": "u", "h": "i", "i": "o", "j": "p",
            "k": "a", "l": "s", "m": "d", "n": "f", "o": "g",
            "p": "h", "q": "j", "r": "k", "s": "l", "t": "z",
            "u": "x", "v": "c", "w": "v", "x": "b", "y": "n",
            "z": "m"
        ]
        
        return String(input.map { char in
            if char.isLowercase {
                return mapping[char] ?? char
            } else if char.isUppercase {
                let lower = Character(char.lowercased())
                return mapping[lower]?.uppercased().first ?? char
            }
            return char
        })
    }
    
    static func customMapDecode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        
        let reverseMapping: [Character: Character] = [
            "q": "a", "w": "b", "e": "c", "r": "d", "t": "e",
            "y": "f", "u": "g", "i": "h", "o": "i", "p": "j",
            "a": "k", "s": "l", "d": "m", "f": "n", "g": "o",
            "h": "p", "j": "q", "k": "r", "l": "s", "z": "t",
            "x": "u", "c": "v", "v": "w", "b": "x", "n": "y",
            "m": "z"
        ]
        
        return String(input.map { char in
            if char.isLowercase {
                return reverseMapping[char] ?? char
            } else if char.isUppercase {
                let lower = Character(char.lowercased())
                return reverseMapping[lower]?.uppercased().first ?? char
            }
            return char
        })
    }
    
    // MARK: - Unicode Escape
    static func unicodeEncode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        
        return input.unicodeScalars.map {
            String(format: "\\u{%04x}", $0.value)
        }.joined()
    }
    
    static func unicodeDecode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        
        var result = ""
        var remainingString = input
        
        while !remainingString.isEmpty {
            if remainingString.hasPrefix("\\u{") {
                remainingString.removeFirst(3)
                if let endIndex = remainingString.firstIndex(of: "}") {
                    let hexString = remainingString[..<endIndex]
                    if let value = UInt32(hexString, radix: 16),
                       let scalar = UnicodeScalar(value) {
                        result.append(Character(scalar))
                    }
                    remainingString = String(remainingString[remainingString.index(after: endIndex)...])
                } else {
                    throw ObfuscationError.decryptionFailed
                }
            } else {
                result.append(remainingString.removeFirst())
            }
        }
        
        return result
    }
    
    // MARK: - Binary
    static func binaryEncode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        guard let data = input.data(using: .utf8) else {
            throw ObfuscationError.invalidInput
        }
        
        return data.map { byte in
            String(byte, radix: 2).padLeft(toLength: 8, withPad: "0")
        }.joined(separator: " ")
    }
    
    static func binaryDecode(_ input: String) throws -> String {
        guard !input.isEmpty else { throw ObfuscationError.emptyInput }
        
        let binaryStrings = input.components(separatedBy: " ")
        var data = Data()
        
        for binary in binaryStrings {
            guard let byte = UInt8(binary, radix: 2) else {
                throw ObfuscationError.decryptionFailed
            }
            data.append(byte)
        }
        
        guard let result = String(data: data, encoding: .utf8) else {
            throw ObfuscationError.decryptionFailed
        }
        return result
    }
}

// MARK: - Helper Extension
extension String {
    func padLeft(toLength: Int, withPad character: Character) -> String {
        let length = self.count
        if length < toLength {
            return String(repeatElement(character, count: toLength - length)) + self
        } else {
            return self
        }
    }
}
