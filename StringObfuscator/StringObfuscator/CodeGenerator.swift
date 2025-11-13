//
//  CodeGenerator.swift
//  StringObfuscator
//

import Foundation

enum ProgrammingLanguage: String, CaseIterable {
    case swift = "Swift"
    case python = "Python"
    case javascript = "JavaScript"
    case java = "Java"
    case csharp = "C#"
    
    var icon: String {
        switch self {
        case .swift: return "swift"
        case .python: return "terminal.fill"
        case .javascript: return "curlybraces"
        case .java: return "cup.and.saucer.fill"
        case .csharp: return "number"
        }
    }
}

class CodeGenerator {
    static let shared = CodeGenerator()
    
    private init() {}
    
    func generateCode(for result: ObfuscationResult, language: ProgrammingLanguage) -> String {
        guard let method = ObfuscationMethod.allCases.first(where: { $0.rawValue == result.method }) else {
            return "// Unsupported method"
        }
        
        switch language {
        case .swift:
            return generateSwiftCode(result: result, method: method)
        case .python:
            return generatePythonCode(result: result, method: method)
        case .javascript:
            return generateJavaScriptCode(result: result, method: method)
        case .java:
            return generateJavaCode(result: result, method: method)
        case .csharp:
            return generateCSharpCode(result: result, method: method)
        }
    }
    
    private func generateSwiftCode(result: ObfuscationResult, method: ObfuscationMethod) -> String {
        switch method {
        case .base64:
            return """
            // Base64 Encoding in Swift
            import Foundation
            
            let originalString = "\(result.originalText)"
            
            // Encode
            if let data = originalString.data(using: .utf8) {
                let encoded = data.base64EncodedString()
                print("Encoded: \\(encoded)")
                // Result: \(result.obfuscatedText)
            }
            
            // Decode
            if let data = Data(base64Encoded: "\(result.obfuscatedText)"),
               let decoded = String(data: data, encoding: .utf8) {
                print("Decoded: \\(decoded)")
            }
            """
            
        case .xor:
            return """
            // XOR Encryption in Swift
            import Foundation
            
            func xorEncrypt(_ input: String, key: String) -> String {
                let inputBytes = Array(input.utf8)
                let keyBytes = Array(key.utf8)
                
                let encrypted = inputBytes.enumerated().map { index, byte in
                    byte ^ keyBytes[index % keyBytes.count]
                }
                
                return Data(encrypted).base64EncodedString()
            }
            
            let encrypted = xorEncrypt("\(result.originalText)", key: "YOUR_KEY")
            // Result: \(result.obfuscatedText)
            """
            
        case .hex:
            return """
            // Hexadecimal Encoding in Swift
            import Foundation
            
            let originalString = "\(result.originalText)"
            
            // Encode
            if let data = originalString.data(using: .utf8) {
                let hex = data.map { String(format: "%02x", $0) }.joined()
                print("Hex: \\(hex)")
                // Result: \(result.obfuscatedText)
            }
            """
            
        default:
            return """
            // \(method.rawValue) in Swift
            // Original: \(result.originalText)
            // Result: \(result.obfuscatedText)
            
            // Implementation code for \(method.rawValue) method
            """
        }
    }
    
    private func generatePythonCode(result: ObfuscationResult, method: ObfuscationMethod) -> String {
        switch method {
        case .base64:
            return """
            # Base64 Encoding in Python
            import base64
            
            original = "\(result.originalText)"
            
            # Encode
            encoded = base64.b64encode(original.encode()).decode()
            print(f"Encoded: {encoded}")
            # Result: \(result.obfuscatedText)
            
            # Decode
            decoded = base64.b64decode("\(result.obfuscatedText)").decode()
            print(f"Decoded: {decoded}")
            """
            
        case .xor:
            return """
            # XOR Encryption in Python
            import base64
            
            def xor_encrypt(text, key):
                encrypted = bytearray()
                for i, char in enumerate(text):
                    encrypted.append(ord(char) ^ ord(key[i % len(key)]))
                return base64.b64encode(encrypted).decode()
            
            encrypted = xor_encrypt("\(result.originalText)", "YOUR_KEY")
            # Result: \(result.obfuscatedText)
            """
            
        case .hex:
            return """
            # Hexadecimal Encoding in Python
            
            original = "\(result.originalText)"
            
            # Encode
            hex_encoded = original.encode().hex()
            print(f"Hex: {hex_encoded}")
            # Result: \(result.obfuscatedText)
            
            # Decode
            decoded = bytes.fromhex("\(result.obfuscatedText)").decode()
            print(f"Decoded: {decoded}")
            """
            
        default:
            return """
            # \(method.rawValue) in Python
            # Original: \(result.originalText)
            # Result: \(result.obfuscatedText)
            
            # Implementation code for \(method.rawValue) method
            """
        }
    }
    
    private func generateJavaScriptCode(result: ObfuscationResult, method: ObfuscationMethod) -> String {
        switch method {
        case .base64:
            return """
            // Base64 Encoding in JavaScript
            
            const original = "\(result.originalText)";
            
            // Encode
            const encoded = btoa(original);
            console.log("Encoded:", encoded);
            // Result: \(result.obfuscatedText)
            
            // Decode
            const decoded = atob("\(result.obfuscatedText)");
            console.log("Decoded:", decoded);
            """
            
        case .hex:
            return """
            // Hexadecimal Encoding in JavaScript
            
            const original = "\(result.originalText)";
            
            // Encode
            const hex = Array.from(original)
                .map(c => c.charCodeAt(0).toString(16).padStart(2, '0'))
                .join('');
            console.log("Hex:", hex);
            // Result: \(result.obfuscatedText)
            """
            
        default:
            return """
            // \(method.rawValue) in JavaScript
            // Original: \(result.originalText)
            // Result: \(result.obfuscatedText)
            
            // Implementation code for \(method.rawValue) method
            """
        }
    }
    
    private func generateJavaCode(result: ObfuscationResult, method: ObfuscationMethod) -> String {
        return """
        // \(method.rawValue) in Java
        // Original: \(result.originalText)
        // Result: \(result.obfuscatedText)
        
        import java.util.Base64;
        
        public class Obfuscator {
            public static void main(String[] args) {
                String original = "\(result.originalText)";
                // Add implementation here
            }
        }
        """
    }
    
    private func generateCSharpCode(result: ObfuscationResult, method: ObfuscationMethod) -> String {
        return """
        // \(method.rawValue) in C#
        // Original: \(result.originalText)
        // Result: \(result.obfuscatedText)
        
        using System;
        using System.Text;
        
        class Obfuscator {
            static void Main() {
                string original = "\(result.originalText)";
                // Add implementation here
            }
        }
        """
    }
}
