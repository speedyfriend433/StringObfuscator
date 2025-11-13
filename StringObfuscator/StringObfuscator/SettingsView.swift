//
//  SettingsView.swift
//  StringObfuscator
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("autoSaveHistory") private var autoSaveHistory = true
    @AppStorage("maxHistoryItems") private var maxHistoryItems = 100
    @AppStorage("defaultMethod") private var defaultMethod = "Base64"
    @AppStorage("hapticFeedback") private var hapticFeedback = true
    
    var body: some View {
        NavigationView {
            Form {
                Section("General") {
                    Toggle("Auto-save History", isOn: $autoSaveHistory)
                    Toggle("Haptic Feedback", isOn: $hapticFeedback)
                }
                
                Section("History") {
                    Stepper("Max History Items: \(maxHistoryItems)",
                           value: $maxHistoryItems,
                           in: 10...500,
                           step: 10)
                }
                
                Section("Default Method") {
                    Picker("Method", selection: $defaultMethod) {
                        ForEach(ObfuscationMethod.allCases) { method in
                            Text(method.rawValue).tag(method.rawValue)
                        }
                    }
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text("2024.01")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section {
                    Link(destination: URL(string: "https://github.com/speedyfriend433/StringObfuscator")!) {
                        HStack {
                            Image(systemName: "link")
                            Text("GitHub Repository")
                        }
                    }
                    
                    Link(destination: URL(string: "https://github.com/sponsors/speedyfriend433?preview=true")!) {
                        HStack {
                            Image(systemName: "questionmark.circle")
                            Text("Support")
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
