//
//  ContentView.swift
//  StringObfuscator
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ObfuscationViewModel()
    @State private var showHistory = false
    @State private var showSettings = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    modeToggle
                    methodPicker
                    inputSection
                    
                    if viewModel.requiresKey {
                        keySection
                    }
                    
                    if viewModel.selectedMethod == .caesar {
                        caesarShiftSection
                    }
                    actionButtons
                    outputSection
                }
                .padding()
            }
            .navigationTitle("String Obfuscator")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showHistory = true }) {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showHistory) {
                HistoryView(historyManager: viewModel.historyManager)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Unknown error")
            }
            .overlay(
                Group {
                    if viewModel.showSuccess {
                        successBanner
                    }
                }
            )
        }
    }
    
    // MARK: - Components
    
    private var modeToggle: some View {
        Picker("Mode", selection: $viewModel.isEncrypting) {
            Text("Encrypt").tag(true)
            Text("Decrypt").tag(false)
        }
        .pickerStyle(.segmented)
    }
    
    private var methodPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Obfuscation Method")
                .font(.headline)
            
            Menu {
                ForEach(ObfuscationMethod.allCases) { method in
                    Button(action: { viewModel.selectedMethod = method }) {
                        Label(method.rawValue, systemImage: method.icon)
                    }
                }
            } label: {
                HStack {
                    Image(systemName: viewModel.selectedMethod.icon)
                    Text(viewModel.selectedMethod.rawValue)
                    Spacer()
                    Image(systemName: "chevron.down")
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
            }
            
            Text(viewModel.selectedMethod.description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Input Text")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.inputText.count) characters")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            TextEditor(text: $viewModel.inputText)
                .frame(minHeight: 120)
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                )
        }
    }
    
    private var keySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Encryption Key")
                    .font(.headline)
                Spacer()
                Button(action: viewModel.generateKey) {
                    Label("Generate", systemImage: "key.fill")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
            }
            
            HStack {
                SecureField("Enter encryption key", text: $viewModel.encryptionKey)
                    .textFieldStyle(.roundedBorder)
                
                Button(action: {
                    viewModel.encryptionKey = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private var caesarShiftSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Caesar Shift: \(viewModel.caesarShift)")
                .font(.headline)
            
            Stepper("Shift Value", value: $viewModel.caesarShift, in: 1...25)
                .labelsHidden()
            
            Slider(value: Binding(
                get: { Double(viewModel.caesarShift) },
                set: { viewModel.caesarShift = Int($0) }
            ), in: 1...25, step: 1)
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button(action: viewModel.process) {
                HStack {
                    if viewModel.isProcessing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: viewModel.isEncrypting ? "lock.fill" : "lock.open.fill")
                    }
                    Text(viewModel.isEncrypting ? "Encrypt" : "Decrypt")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.canProcess ? Color.blue : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .disabled(!viewModel.canProcess)
            
            Button(action: viewModel.swapInputOutput) {
                Image(systemName: "arrow.up.arrow.down")
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
            }
            .disabled(viewModel.outputText.isEmpty)
            
            Button(action: viewModel.clearAll) {
                Image(systemName: "trash")
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
            }
        }
    }
    
    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Output Text")
                    .font(.headline)
                Spacer()
                if !viewModel.outputText.isEmpty {
                    Button(action: viewModel.copyToClipboard) {
                        Label("Copy", systemImage: "doc.on.doc")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                }
            }
            
            TextEditor(text: .constant(viewModel.outputText))
                .frame(minHeight: 120)
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.green.opacity(0.3), lineWidth: 1)
                )
        }
    }
    
    private var successBanner: some View {
        VStack {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("Success!")
                    .fontWeight(.semibold)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(10)
            .shadow(radius: 10)
            Spacer()
        }
        .padding()
        .transition(.move(edge: .top).combined(with: .opacity))
        .animation(.spring(), value: viewModel.showSuccess)
    }
}
