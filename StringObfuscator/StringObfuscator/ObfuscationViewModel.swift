//
//  ObfuscationViewModel.swift
//  StringObfuscator
//

import Foundation
import Combine
import SwiftUI

class ObfuscationViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var outputText: String = ""
    @Published var selectedMethod: ObfuscationMethod = .base64
    @Published var encryptionKey: String = ""
    @Published var caesarShift: Int = 13
    @Published var isEncrypting: Bool = true
    @Published var isProcessing: Bool = false
    @Published var errorMessage: String?
    @Published var showError: Bool = false
    @Published var showSuccess: Bool = false
    
    private let service = ObfuscationService.shared
    let historyManager = HistoryManager()
    
    // MARK: - Main Actions
    func process() {
        guard !inputText.isEmpty else {
            showErrorAlert("Input cannot be empty")
            return
        }
        
        isProcessing = true
        errorMessage = nil
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            do {
                let result: String
                
                if self.isEncrypting {
                    result = try self.service.obfuscate(
                        self.inputText,
                        method: self.selectedMethod,
                        key: self.encryptionKey.isEmpty ? nil : self.encryptionKey,
                        shift: self.caesarShift
                    )
                } else {
                    result = try self.service.deobfuscate(
                        self.inputText,
                        method: self.selectedMethod,
                        key: self.encryptionKey.isEmpty ? nil : self.encryptionKey,
                        shift: self.caesarShift
                    )
                }
                
                DispatchQueue.main.async {
                    self.outputText = result
                    self.isProcessing = false
                    self.showSuccess = true
                    
                    let historyResult = ObfuscationResult(
                        originalText: self.inputText,
                        obfuscatedText: result,
                        method: self.selectedMethod,
                        isEncryption: self.isEncrypting
                    )
                    self.historyManager.addResult(historyResult)
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        self.showSuccess = false
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.isProcessing = false
                    self.showErrorAlert(error.localizedDescription)
                }
            }
        }
    }
    
    func copyToClipboard() {
        UIPasteboard.general.string = outputText
        showSuccess = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.showSuccess = false
        }
    }
    
    func swapInputOutput() {
        let temp = inputText
        inputText = outputText
        outputText = temp
        isEncrypting.toggle()
    }
    
    func clearAll() {
        inputText = ""
        outputText = ""
        encryptionKey = ""
        errorMessage = nil
    }
    
    func generateKey() {
        encryptionKey = service.generateRandomKey()
    }
    
    private func showErrorAlert(_ message: String) {
        errorMessage = message
        showError = true
    }
    
    // MARK: - Validation
    var isValidInput: Bool {
        !inputText.isEmpty
    }
    
    var requiresKey: Bool {
        selectedMethod.requiresKey
    }
    
    var isKeyValid: Bool {
        if requiresKey {
            return !encryptionKey.isEmpty
        }
        return true
    }
    
    var canProcess: Bool {
        isValidInput && isKeyValid && !isProcessing
    }
}
