//
//  CodeGeneratorView.swift
//  StringObfuscator
//

import SwiftUI

struct CodeGeneratorView: View {
    let result: ObfuscationResult
    @Binding var selectedLanguage: ProgrammingLanguage
    @Environment(\.dismiss) var dismiss
    @State private var generatedCode = ""
    @State private var showCopied = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("Language", selection: $selectedLanguage) {
                    ForEach(ProgrammingLanguage.allCases, id: \.self) { lang in
                        Text(lang.rawValue).tag(lang)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                
                ScrollView {
                    Text(generatedCode)
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(Color(.systemGray6))
                
                Button(action: copyCode) {
                    HStack {
                        Image(systemName: showCopied ? "checkmark" : "doc.on.doc")
                        Text(showCopied ? "Copied!" : "Copy Code")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .padding()
            }
            .navigationTitle("Code Generator")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear {
            generateCode()
        }
        .onChange(of: selectedLanguage) { _ in
            generateCode()
        }
    }
    
    private func generateCode() {
        generatedCode = CodeGenerator.shared.generateCode(for: result, language: selectedLanguage)
    }
    
    private func copyCode() {
        UIPasteboard.general.string = generatedCode
        showCopied = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            showCopied = false
        }
    }
}
