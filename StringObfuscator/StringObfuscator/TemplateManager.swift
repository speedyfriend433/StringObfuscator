//
//  TemplateManager.swift
//  StringObfuscator
//

import Foundation
import Combine

class TemplateManager: ObservableObject {
    @Published var templates: [MultiLayerTemplate] = []
    
    private let userDefaults = UserDefaults.standard
    private let templatesKey = "obfuscation_templates"
    
    init() {
        loadTemplates()
    }
    
    func saveTemplate(_ template: MultiLayerTemplate) {
        if let index = templates.firstIndex(where: { $0.id == template.id }) {
            templates[index] = template
        } else {
            templates.append(template)
        }
        persistTemplates()
    }
    
    func deleteTemplate(_ template: MultiLayerTemplate) {
        templates.removeAll { $0.id == template.id }
        persistTemplates()
    }
    
    func duplicateTemplate(_ template: MultiLayerTemplate) {
        let duplicate = MultiLayerTemplate(
            name: "\(template.name) (Copy)",
            layers: template.layers.map { layer in
                ObfuscationLayer(
                    method: ObfuscationMethod.allCases.first(where: { $0.rawValue == layer.method }) ?? .base64,
                    key: layer.key,
                    shift: layer.shift,
                    order: layer.order
                )
            }
        )
        saveTemplate(duplicate)
    }
    
    private func persistTemplates() {
        if let encoded = try? JSONEncoder().encode(templates) {
            userDefaults.set(encoded, forKey: templatesKey)
        }
    }
    
    private func loadTemplates() {
        if let data = userDefaults.data(forKey: templatesKey),
           let decoded = try? JSONDecoder().decode([MultiLayerTemplate].self, from: data) {
            templates = decoded
        }
    }
}
