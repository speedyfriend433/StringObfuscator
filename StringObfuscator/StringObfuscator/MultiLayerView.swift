//
//  MultiLayerView.swift
//  StringObfuscator
//

import SwiftUI
import Combine

struct MultiLayerView: View {
    @StateObject private var viewModel = MultiLayerViewModel()
    @StateObject private var templateManager = TemplateManager()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                inputSection
                Divider()
                layersSection
                Divider()
                actionButtons
                
                if !viewModel.outputText.isEmpty {
                    outputSection
                }
            }
            .navigationTitle("Multi-Layer Obfuscation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { viewModel.showingSaveTemplate = true }) {
                            Label("Save as Template", systemImage: "square.and.arrow.down")
                        }
                        .disabled(viewModel.layers.isEmpty)
                        
                        Button(action: { viewModel.showingTemplates = true }) {
                            Label("Load Template", systemImage: "folder")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingSaveTemplate) {
                SaveTemplateView(layers: viewModel.layers, templateManager: templateManager)
            }
            .sheet(isPresented: $viewModel.showingTemplates) {
                TemplateListView(templateManager: templateManager, onSelect: { template in
                    viewModel.loadTemplate(template)
                })
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Unknown error")
            }
        }
    }
    
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Input Text")
                .font(.headline)
                .padding(.horizontal)
            
            TextEditor(text: $viewModel.inputText)
                .frame(height: 100)
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
        }
        .padding(.vertical)
    }
    
    private var layersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Obfuscation Layers")
                    .font(.headline)
                
                Spacer()
                
                Button(action: viewModel.addLayer) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
            .padding(.horizontal)
            
            if viewModel.layers.isEmpty {
                Text("No layers added. Tap + to add a layer.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.layers.enumerated()), id: \.element.id) { index, layer in
                            LayerCard(
                                layer: layer,
                                index: index,
                                onDelete: { viewModel.removeLayer(layer) },
                                onMoveUp: index > 0 ? { viewModel.moveLayer(from: index, to: index - 1) } : nil,
                                onMoveDown: index < viewModel.layers.count - 1 ? { viewModel.moveLayer(from: index, to: index + 1) } : nil
                            )
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button(action: viewModel.processLayers) {
                HStack {
                    if viewModel.isProcessing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    }
                    Text("Apply Layers")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.canProcess ? Color.blue : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .disabled(!viewModel.canProcess)
            
            Button(action: viewModel.clearAll) {
                Image(systemName: "trash")
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
            }
        }
        .padding()
    }
    
    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Output")
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    UIPasteboard.general.string = viewModel.outputText
                }) {
                    Label("Copy", systemImage: "doc.on.doc")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
            }
            .padding(.horizontal)
            
            ScrollView {
                Text(viewModel.outputText)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
            }
            .frame(height: 120)
            .padding(.horizontal)
        }
        .padding(.vertical)
    }
}

struct LayerCard: View {
    let layer: ObfuscationLayer
    let index: Int
    let onDelete: () -> Void
    let onMoveUp: (() -> Void)?
    let onMoveDown: (() -> Void)?
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 8) {
                Button(action: { onMoveUp?() }) {
                    Image(systemName: "chevron.up")
                        .font(.caption)
                }
                .disabled(onMoveUp == nil)
                
                Text("\(index + 1)")
                    .font(.caption)
                    .fontWeight(.bold)
                
                Button(action: { onMoveDown?() }) {
                    Image(systemName: "chevron.down")
                        .font(.caption)
                }
                .disabled(onMoveDown == nil)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                if let method = ObfuscationMethod.allCases.first(where: { $0.rawValue == layer.method }) {
                    HStack {
                        Image(systemName: method.icon)
                        Text(method.rawValue)
                            .fontWeight(.semibold)
                    }
                }
                
                if let key = layer.key, !key.isEmpty {
                    Text("Key: \(String(key.prefix(10)))...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

class MultiLayerViewModel: ObservableObject {
    @Published var inputText = ""
    @Published var outputText = ""
    @Published var layers: [ObfuscationLayer] = []
    @Published var isProcessing = false
    @Published var showError = false
    @Published var errorMessage: String?
    @Published var showingSaveTemplate = false
    @Published var showingTemplates = false
    
    private let service = MultiLayerObfuscationService.shared
    
    var canProcess: Bool {
        !inputText.isEmpty && !layers.isEmpty && !isProcessing
    }
    
    func addLayer() {
        let newLayer = ObfuscationLayer(
            method: .base64,
            order: layers.count
        )
        layers.append(newLayer)
    }
    
    func removeLayer(_ layer: ObfuscationLayer) {
        layers.removeAll { $0.id == layer.id }
        reorderLayers()
    }
    
    func moveLayer(from source: Int, to destination: Int) {
        layers.move(fromOffsets: IndexSet(integer: source), toOffset: destination > source ? destination + 1 : destination)
        reorderLayers()
    }
    
    private func reorderLayers() {
        for (index, _) in layers.enumerated() {
            layers[index].order = index
        }
    }
    
    func processLayers() {
        isProcessing = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            do {
                let result = try self.service.applyLayers(self.inputText, layers: self.layers)
                
                DispatchQueue.main.async {
                    self.outputText = result
                    self.isProcessing = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.showError = true
                    self.isProcessing = false
                }
            }
        }
    }
    
    func loadTemplate(_ template: MultiLayerTemplate) {
        layers = template.layers
        showingTemplates = false
    }
    
    func clearAll() {
        inputText = ""
        outputText = ""
        layers.removeAll()
    }
}
