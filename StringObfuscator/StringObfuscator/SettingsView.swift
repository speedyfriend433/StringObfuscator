//
//  SettingsView.swift
//  StringObfuscator
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var themeManager: ThemeManager
    
    @AppStorage("autoSaveHistory") private var autoSaveHistory = true
    @AppStorage("maxHistoryItems") private var maxHistoryItems = 100
    @AppStorage("defaultMethod") private var defaultMethod = "Base64"
    @AppStorage("hapticFeedback") private var hapticFeedback = true
    
    var body: some View {
        NavigationView {
            ZStack {
                ThemeManager.Colors.background.ignoresSafeArea()
                
                List {
                    Section {
                        Toggle(isOn: $themeManager.isDarkMode) {
                            HStack(spacing: 12) {
                                Image(systemName: themeManager.isDarkMode ? "moon.fill" : "sun.max.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(ThemeManager.Colors.accent)
                                    .frame(width: 28)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Dark Mode")
                                        .font(.system(size: 15))
                                        .foregroundColor(ThemeManager.Colors.primaryText)
                                    
                                    Text("Use dark color scheme")
                                        .font(.system(size: 12))
                                        .foregroundColor(ThemeManager.Colors.secondaryText)
                                }
                            }
                        }
                        .tint(ThemeManager.Colors.accent)
                    } header: {
                        sectionHeader("Appearance")
                    }
                    .listRowBackground(ThemeManager.Colors.secondaryBackground)
                    
                    Section {
                        Toggle(isOn: $autoSaveHistory) {
                            settingRow(
                                icon: "clock.arrow.circlepath",
                                title: "Auto-save History",
                                subtitle: "Automatically save operations"
                            )
                        }
                        .tint(ThemeManager.Colors.accent)
                        
                        Toggle(isOn: $hapticFeedback) {
                            settingRow(
                                icon: "hand.tap",
                                title: "Haptic Feedback",
                                subtitle: "Vibration on interactions"
                            )
                        }
                        .tint(ThemeManager.Colors.accent)
                    } header: {
                        sectionHeader("General")
                    }
                    .listRowBackground(ThemeManager.Colors.secondaryBackground)
                    
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            settingRow(
                                icon: "tray.full",
                                title: "Max History Items",
                                subtitle: "\(maxHistoryItems) items"
                            )
                            
                            Slider(value: Binding(
                                get: { Double(maxHistoryItems) },
                                set: { maxHistoryItems = Int($0) }
                            ), in: 10...500, step: 10)
                            .tint(ThemeManager.Colors.accent)
                        }
                    } header: {
                        sectionHeader("History")
                    }
                    .listRowBackground(ThemeManager.Colors.secondaryBackground)
                    
                    Section {
                        Picker(selection: $defaultMethod) {
                            ForEach(ObfuscationMethod.allCases) { method in
                                Text(method.rawValue).tag(method.rawValue)
                            }
                        } label: {
                            settingRow(
                                icon: "star",
                                title: "Default Method",
                                subtitle: defaultMethod
                            )
                        }
                        .tint(ThemeManager.Colors.accent)
                    } header: {
                        sectionHeader("Defaults")
                    }
                    .listRowBackground(ThemeManager.Colors.secondaryBackground)
                    
                    Section {
                        infoRow(label: "Version", value: "1.0.0")
                        infoRow(label: "Build", value: "2024.01")
                        infoRow(label: "Methods", value: "\(ObfuscationMethod.allCases.count)")
                    } header: {
                        sectionHeader("About")
                    }
                    .listRowBackground(ThemeManager.Colors.secondaryBackground)
                    
                    Section {
                        linkRow(icon: "link", title: "Documentation", url: "https://github.com")
                        linkRow(icon: "questionmark.circle", title: "Support", url: "https://support.apple.com")
                        linkRow(icon: "star.fill", title: "Rate App", url: "https://apps.apple.com")
                    } header: {
                        sectionHeader("Resources")
                    }
                    .listRowBackground(ThemeManager.Colors.secondaryBackground)
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Text("Done")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(ThemeManager.Colors.accent)
                    }
                }
            }
        }
        .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
    }
    
    // MARK: - Helper Views
    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(ThemeManager.Colors.secondaryText)
            .tracking(0.5)
    }
    
    private func settingRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(ThemeManager.Colors.accent)
                .frame(width: 28)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
            }
        }
    }
    
    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(ThemeManager.Colors.primaryText)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15))
                .foregroundColor(ThemeManager.Colors.secondaryText)
        }
    }
    
    private func linkRow(icon: String, title: String, url: String) -> some View {
        Link(destination: URL(string: url)!) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(ThemeManager.Colors.accent)
                    .frame(width: 28)
                
                Text(title)
                    .font(.system(size: 15))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                
                Spacer()
                
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
            }
        }
    }
}
