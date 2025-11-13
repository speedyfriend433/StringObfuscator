//
//  SaveTemplateView.swift
//  StringObfuscator
//

import SwiftUI

struct SaveTemplateView: View {
    let layers: [ObfuscationLayer]
    @ObservedObject var templateManager: TemplateManager
    @Environment(\.dismiss) var dismiss
    @State private var templateName = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Template Name") {
                    TextField("Enter template name", text: $templateName)
                }
                
                Section("Layers") {
                    ForEach(Array(layers.enumerated()), id: \.element.id) { index, layer in
                        if let method = ObfuscationMethod.allCases.first(where: { $0.rawValue == layer.method }) {
                            HStack {
                                Text("\(index + 1).")
                                    .foregroundColor(.secondary)
                                Image(systemName: method.icon)
                                Text(method.rawValue)
                            }
                        }
                    }
                }
                
                Section {
                    Button("Save Template") {
                        let template = MultiLayerTemplate(name: templateName, layers: layers)
                        templateManager.saveTemplate(template)
                        dismiss()
                    }
                    .disabled(templateName.isEmpty)
                }
            }
            .navigationTitle("Save Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct TemplateListView: View {
    @ObservedObject var templateManager: TemplateManager
    let onSelect: (MultiLayerTemplate) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            List {
                if templateManager.templates.isEmpty {
                    ContentUnavailableView(
                        "No Templates",
                        systemImage: "folder",
                        description: Text("Save multi-layer configurations as templates")
                    )
                } else {
                    ForEach(templateManager.templates) { template in
                        Button(action: {
                            onSelect(template)
                            dismiss()
                        }) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(template.name)
                                    .font(.headline)
                                
                                Text("\(template.layers.count) layers")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                templateManager.deleteTemplate(template)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            
                            Button {
                                templateManager.duplicateTemplate(template)
                            } label: {
                                Label("Duplicate", systemImage: "doc.on.doc")
                            }
                            .tint(.blue)
                        }
                    }
                }
            }
            .navigationTitle("Templates")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
