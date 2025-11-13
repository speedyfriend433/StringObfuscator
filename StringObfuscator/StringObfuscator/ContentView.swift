//
//  ContentView.swift
//  StringObfuscator
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ObfuscationViewModel()
    @StateObject private var analyticsManager = AnalyticsManager()
    @StateObject private var themeManager = ThemeManager()
    
    @State private var showHistory = false
    @State private var showSettings = false
    @State private var showQRCode = false
    @State private var showBatchProcessing = false
    @State private var showMultiLayer = false
    @State private var showAnalytics = false
    @State private var showCodeGenerator = false
    @State private var selectedLanguage: ProgrammingLanguage = .swift
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    quickActionsGrid
                    mainContentSection
                }
                .padding()
            }
            .background(ThemeManager.Colors.background.ignoresSafeArea())
            .navigationTitle("Obfuscator")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape")
                            .foregroundColor(ThemeManager.Colors.primaryText)
                    }
                }
            }
            .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
            .sheet(isPresented: $showHistory) {
                HistoryView(historyManager: viewModel.historyManager)
                    .environmentObject(themeManager)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environmentObject(themeManager)
            }
            .sheet(isPresented: $showQRCode) {
                QRCodeView(text: viewModel.outputText)
                    .environmentObject(themeManager)
            }
            .sheet(isPresented: $showBatchProcessing) {
                BatchProcessingView()
                    .environmentObject(themeManager)
            }
            .sheet(isPresented: $showMultiLayer) {
                MultiLayerView()
                    .environmentObject(themeManager)
            }
            .sheet(isPresented: $showAnalytics) {
                AnalyticsView(analyticsManager: analyticsManager)
                    .environmentObject(themeManager)
            }
            .sheet(isPresented: $showCodeGenerator) {
                CodeGeneratorView(
                    result: createCurrentResult(),
                    selectedLanguage: $selectedLanguage
                )
                .environmentObject(themeManager)
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Unknown error")
            }
        }
    }
    
    // MARK: - Quick Actions Grid
    private var quickActionsGrid: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Quick Actions")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
                    .textCase(.uppercase)
                    .tracking(0.5)
                Spacer()
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 10) {
                QuickActionItem(
                    icon: "square.stack.3d.up",
                    title: "Multi-Layer",
                    action: { showMultiLayer = true }
                )
                
                QuickActionItem(
                    icon: "rectangle.stack",
                    title: "Batch",
                    action: { showBatchProcessing = true }
                )
                
                QuickActionItem(
                    icon: "qrcode",
                    title: "QR Code",
                    action: { showQRCode = true }
                )
                .opacity(viewModel.outputText.isEmpty ? 0.4 : 1.0)
                .disabled(viewModel.outputText.isEmpty)
                
                QuickActionItem(
                    icon: "chevron.left.forwardslash.chevron.right",
                    title: "Code Gen",
                    action: { showCodeGenerator = true }
                )
                .opacity(viewModel.outputText.isEmpty ? 0.4 : 1.0)
                .disabled(viewModel.outputText.isEmpty)
                
                QuickActionItem(
                    icon: "chart.bar",
                    title: "Analytics",
                    action: { showAnalytics = true }
                )
                
                QuickActionItem(
                    icon: "clock",
                    title: "History",
                    action: { showHistory = true }
                )
            }
        }
    }
    
    // MARK: - Main Content
    private var mainContentSection: some View {
        VStack(spacing: 16) {
            selectionSection
            inputSection
            
            if viewModel.requiresKey {
                keyInputSection
            }
            
            if viewModel.selectedMethod == .caesar {
                caesarShiftSection
            }
            actionButtonsSection
            
            if !viewModel.outputText.isEmpty {
                outputSection
            }
        }
    }
    
    // MARK: - Selection Section
    private var selectionSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 0) {
                ModeButton(
                    title: "Encrypt",
                    isSelected: viewModel.isEncrypting,
                    action: { viewModel.isEncrypting = true }
                )
                
                ModeButton(
                    title: "Decrypt",
                    isSelected: !viewModel.isEncrypting,
                    action: { viewModel.isEncrypting = false }
                )
            }
            .frame(height: 44)
            .background(ThemeManager.Colors.tertiaryBackground)
            .cornerRadius(10)
            
            Menu {
                ForEach(ObfuscationMethod.allCases) { method in
                    Button(action: { viewModel.selectedMethod = method }) {
                        HStack {
                            Image(systemName: method.icon)
                            Text(method.rawValue)
                        }
                    }
                }
            } label: {
                HStack {
                    Image(systemName: viewModel.selectedMethod.icon)
                        .font(.system(size: 16))
                        .foregroundColor(ThemeManager.Colors.secondaryText)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.selectedMethod.rawValue)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(ThemeManager.Colors.primaryText)
                        
                        Text(viewModel.selectedMethod.description)
                            .font(.system(size: 12))
                            .foregroundColor(ThemeManager.Colors.secondaryText)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(ThemeManager.Colors.secondaryText)
                }
                .padding()
                .background(ThemeManager.Colors.secondaryBackground)
                .cornerRadius(10)
            }
        }
    }
    
    // MARK: - Input Section
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("INPUT")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
                    .tracking(1)
                
                Spacer()
                
                Text("\(viewModel.inputText.count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
                    .monospacedDigit()
            }
            
            ZStack(alignment: .topLeading) {
                if viewModel.inputText.isEmpty {
                    Text("Enter text to obfuscate...")
                        .font(.system(size: 15))
                        .foregroundColor(ThemeManager.Colors.secondaryText.opacity(0.5))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 12)
                }
                
                TextEditor(text: $viewModel.inputText)
                    .font(.system(size: 15, design: .monospaced))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                    .scrollContentBackground(.hidden)
                    .padding(4)
            }
            .frame(minHeight: 120)
            .background(ThemeManager.Colors.tertiaryBackground)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(ThemeManager.Colors.border, lineWidth: 1)
            )
        }
    }
    
    // MARK: - Key Input Section
    private var keyInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("ENCRYPTION KEY")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
                    .tracking(1)
                
                Spacer()
                
                Button(action: viewModel.generateKey) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 10))
                        Text("Generate")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(ThemeManager.Colors.accent)
                }
            }
            
            HStack {
                SecureField("", text: $viewModel.encryptionKey, prompt: Text("Enter key...").foregroundColor(ThemeManager.Colors.secondaryText.opacity(0.5)))
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(ThemeManager.Colors.tertiaryBackground)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(ThemeManager.Colors.border, lineWidth: 1)
                    )
                
                if !viewModel.encryptionKey.isEmpty {
                    Button(action: { viewModel.encryptionKey = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(ThemeManager.Colors.secondaryText)
                    }
                }
            }
        }
    }
    
    // MARK: - Caesar Shift Section
    private var caesarShiftSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("SHIFT VALUE")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
                    .tracking(1)
                
                Spacer()
                
                Text("\(viewModel.caesarShift)")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                    .monospacedDigit()
            }
            
            Slider(
                value: Binding(
                    get: { Double(viewModel.caesarShift) },
                    set: { viewModel.caesarShift = Int($0) }
                ),
                in: 1...25,
                step: 1
            )
            .tint(ThemeManager.Colors.accent)
        }
    }
    
    // MARK: - Action Buttons
    private var actionButtonsSection: some View {
        HStack(spacing: 10) {
            Button(action: {
                let startTime = Date()
                viewModel.process()
                let processingTime = Date().timeIntervalSince(startTime)
                
                if !viewModel.outputText.isEmpty {
                    analyticsManager.recordOperation(
                        method: viewModel.selectedMethod,
                        isEncryption: viewModel.isEncrypting,
                        characterCount: viewModel.inputText.count,
                        processingTime: processingTime
                    )
                }
            }) {
                HStack(spacing: 8) {
                    if viewModel.isProcessing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: ThemeManager.Colors.secondaryBackground))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: viewModel.isEncrypting ? "lock.fill" : "lock.open.fill")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    Text(viewModel.isEncrypting ? "Encrypt" : "Decrypt")
                        .font(.system(size: 15, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(viewModel.canProcess ? ThemeManager.Colors.accent : ThemeManager.Colors.tertiaryBackground)
                .foregroundColor(viewModel.canProcess ? ThemeManager.Colors.secondaryBackground : ThemeManager.Colors.secondaryText)
                .cornerRadius(10)
            }
            .disabled(!viewModel.canProcess)
            
            Button(action: viewModel.swapInputOutput) {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(viewModel.outputText.isEmpty ? ThemeManager.Colors.secondaryText : ThemeManager.Colors.primaryText)
                    .frame(width: 48, height: 48)
                    .background(ThemeManager.Colors.tertiaryBackground)
                    .cornerRadius(10)
            }
            .disabled(viewModel.outputText.isEmpty)
            
            Button(action: viewModel.clearAll) {
                Image(systemName: "trash")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                    .frame(width: 48, height: 48)
                    .background(ThemeManager.Colors.tertiaryBackground)
                    .cornerRadius(10)
            }
        }
    }
    
    // MARK: - Output Section
    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("OUTPUT")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
                    .tracking(1)
                
                Spacer()
                
                Menu {
                    Button(action: viewModel.copyToClipboard) {
                        Label("Copy", systemImage: "doc.on.doc")
                    }
                    
                    Button(action: { showQRCode = true }) {
                        Label("Generate QR", systemImage: "qrcode")
                    }
                    
                    Button(action: { showCodeGenerator = true }) {
                        Label("Generate Code", systemImage: "chevron.left.forwardslash.chevron.right")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 16))
                        .foregroundColor(ThemeManager.Colors.primaryText)
                }
            }
            
            ScrollView {
                Text(viewModel.outputText)
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
            }
            .frame(minHeight: 120, maxHeight: 200)
            .background(ThemeManager.Colors.tertiaryBackground)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(ThemeManager.Colors.border, lineWidth: 1)
            )
        }
    }
    
    private func createCurrentResult() -> ObfuscationResult {
        ObfuscationResult(
            originalText: viewModel.inputText,
            obfuscatedText: viewModel.outputText,
            method: viewModel.selectedMethod,
            isEncryption: viewModel.isEncrypting
        )
    }
}

// MARK: - Quick Action Item Component
struct QuickActionItem: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                    .frame(height: 24)
                
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 70)
            .background(ThemeManager.Colors.secondaryBackground)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(ThemeManager.Colors.border, lineWidth: 1)
            )
        }
    }
}

// MARK: - Mode Button Component
struct ModeButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? ThemeManager.Colors.secondaryBackground : ThemeManager.Colors.secondaryText)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(isSelected ? ThemeManager.Colors.accent : Color.clear)
                .cornerRadius(8)
        }
        .padding(.horizontal, 2)
    }
}
