//
//  BatchProcessingView.swift
//  StringObfuscator
//

import SwiftUI
import Combine

struct BatchProcessingView: View {
    @StateObject private var viewModel = BatchProcessingViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                inputSection
                
                Divider()
                
                if !viewModel.results.isEmpty {
                    resultsList
                }
            }
            .navigationTitle("Batch Processing")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { viewModel.showingImportPicker = true }) {
                            Label("Import CSV", systemImage: "doc.text")
                        }
                        
                        Button(action: viewModel.exportResults) {
                            Label("Export Results", systemImage: "square.and.arrow.up")
                        }
                        .disabled(viewModel.results.isEmpty)
                        
                        Button(action: viewModel.clearAll) {
                            Label("Clear All", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingExport) {
                if let url = viewModel.exportURL {
                    ShareSheet(items: [url])
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Unknown error")
            }
        }
    }
    
    private var inputSection: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Method")
                    .font(.headline)
                
                Picker("Method", selection: $viewModel.selectedMethod) {
                    ForEach(ObfuscationMethod.allCases) { method in
                        Text(method.rawValue).tag(method)
                    }
                }
                .pickerStyle(.menu)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Input (one per line)")
                    .font(.headline)
                
                TextEditor(text: $viewModel.inputText)
                    .frame(height: 150)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
            }
            
            Button(action: viewModel.processBatch) {
                HStack {
                    if viewModel.isProcessing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    }
                    Text("Process \(viewModel.inputLines.count) Items")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.canProcess ? Color.blue : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .disabled(!viewModel.canProcess)
        }
        .padding()
    }
    
    private var resultsList: some View {
        List {
            Section {
                ForEach(Array(viewModel.results.enumerated()), id: \.offset) { index, result in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Item \(index + 1)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            if case .success = result {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            } else {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.red)
                            }
                        }
                        
                        switch result {
                        case .success(let value):
                            Text(value)
                                .font(.system(.body, design: .monospaced))
                                .textSelection(.enabled)
                        case .failure(let error):
                            Text(error.localizedDescription)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    .padding(.vertical, 4)
                }
            } header: {
                HStack {
                    Text("Results")
                    Spacer()
                    Text("\(viewModel.successCount)/\(viewModel.results.count) successful")
                        .font(.caption)
                }
            }
        }
    }
}

class BatchProcessingViewModel: ObservableObject {
    @Published var inputText = ""
    @Published var selectedMethod: ObfuscationMethod = .base64
    @Published var results: [Result<String, Error>] = []
    @Published var isProcessing = false
    @Published var showError = false
    @Published var errorMessage: String?
    @Published var showingImportPicker = false
    @Published var showingExport = false
    @Published var exportURL: URL?
    
    private let service = ObfuscationService.shared
    
    var inputLines: [String] {
        inputText.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
    
    var canProcess: Bool {
        !inputLines.isEmpty && !isProcessing
    }
    
    var successCount: Int {
        results.filter {
            if case .success = $0 { return true }
            return false
        }.count
    }
    
    func processBatch() {
        isProcessing = true
        results.removeAll()
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let processedResults = self.inputLines.map { line -> Result<String, Error> in
                Result {
                    try self.service.obfuscate(line, method: self.selectedMethod)
                }
            }
            
            DispatchQueue.main.async {
                self.results = processedResults
                self.isProcessing = false
            }
        }
    }
    
    func clearAll() {
        inputText = ""
        results.removeAll()
    }
    
    func exportResults() {
        let successfulResults = results.compactMap { result -> String? in
            if case .success(let value) = result {
                return value
            }
            return nil
        }
        
        let content = successfulResults.joined(separator: "\n")
        
        do {
            exportURL = try FileManagerService.shared.exportToText(content, filename: "batch_results_\(Date().timeIntervalSince1970)")
            showingExport = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
