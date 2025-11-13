//
//  AnalyticsView.swift
//  StringObfuscator
//

import SwiftUI
import Charts

struct AnalyticsView: View {
    @ObservedObject var analyticsManager: AnalyticsManager
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                ThemeManager.Colors.background.ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 16) {
                        statsGrid
                        
                        if #available(iOS 16.0, *) {
                            chartSection
                        }
                        methodUsageSection
                    }
                    .padding()
                }
            }
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Text("Done")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(ThemeManager.Colors.accent)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { analyticsManager.resetAnalytics() }) {
                        Image(systemName: "arrow.counterclockwise")
                            .foregroundColor(ThemeManager.Colors.accent)
                    }
                }
            }
        }
        .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
    }
    
    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(
                title: "Operations",
                value: "\(analyticsManager.analytics.totalOperations)",
                icon: "number"
            )
            
            StatCard(
                title: "Encryptions",
                value: "\(analyticsManager.analytics.encryptionCount)",
                icon: "lock.fill"
            )
            
            StatCard(
                title: "Decryptions",
                value: "\(analyticsManager.analytics.decryptionCount)",
                icon: "lock.open.fill"
            )
            
            StatCard(
                title: "Characters",
                value: formatNumber(analyticsManager.analytics.totalCharactersProcessed),
                icon: "textformat"
            )
        }
    }
    
    @available(iOS 16.0, *)
    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("LAST 7 DAYS")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(ThemeManager.Colors.secondaryText)
                .tracking(0.5)
            
            Chart {
                ForEach(analyticsManager.analytics.last7DaysUsage, id: \.date) { item in
                    BarMark(
                        x: .value("Date", formatDate(item.date)),
                        y: .value("Count", item.count)
                    )
                    .foregroundStyle(ThemeManager.Colors.accent)
                    .cornerRadius(4)
                }
            }
            .frame(height: 180)
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel()
                        .font(.system(size: 10))
                        .foregroundStyle(ThemeManager.Colors.secondaryText)
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .font(.system(size: 10))
                        .foregroundStyle(ThemeManager.Colors.secondaryText)
                }
            }
            .padding()
            .background(ThemeManager.Colors.secondaryBackground)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(ThemeManager.Colors.border, lineWidth: 1)
            )
        }
    }
    
    private var methodUsageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("METHOD USAGE")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(ThemeManager.Colors.secondaryText)
                .tracking(0.5)
            
            VStack(spacing: 8) {
                if analyticsManager.analytics.methodUsage.isEmpty {
                    Text("No data available")
                        .font(.system(size: 14))
                        .foregroundColor(ThemeManager.Colors.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 20)
                } else {
                    ForEach(analyticsManager.analytics.methodUsage.sorted(by: { $0.value > $1.value }), id: \.key) { method, count in
                        MethodUsageRow(method: method, count: count, total: analyticsManager.analytics.totalOperations)
                    }
                }
            }
            .padding()
            .background(ThemeManager.Colors.secondaryBackground)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(ThemeManager.Colors.border, lineWidth: 1)
            )
        }
    }
    
    private func formatNumber(_ number: Int) -> String {
        if number >= 1000000 {
            return String(format: "%.1fM", Double(number) / 1000000.0)
        } else if number >= 1000 {
            return String(format: "%.1fK", Double(number) / 1000.0)
        }
        return "\(number)"
    }
    
    private func formatDate(_ dateString: String) -> String {
        let components = dateString.split(separator: "-")
        if components.count == 3 {
            return "\(components[1])/\(components[2])"
        }
        return dateString
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(ThemeManager.Colors.accent)
                
                Spacer()
            }
            
            Text(value)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(ThemeManager.Colors.primaryText)
                .monospacedDigit()
            
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(ThemeManager.Colors.secondaryText)
                .textCase(.uppercase)
                .tracking(0.5)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ThemeManager.Colors.secondaryBackground)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(ThemeManager.Colors.border, lineWidth: 1)
        )
    }
}

struct MethodUsageRow: View {
    let method: String
    let count: Int
    let total: Int
    
    var percentage: Double {
        total > 0 ? (Double(count) / Double(total)) * 100 : 0
    }
    
    var body: some View {
        VStack(spacing: 6) {
            HStack {
                if let obfMethod = ObfuscationMethod.allCases.first(where: { $0.rawValue == method }) {
                    Image(systemName: obfMethod.icon)
                        .font(.system(size: 12))
                        .foregroundColor(ThemeManager.Colors.secondaryText)
                        .frame(width: 20)
                }
                
                Text(method)
                    .font(.system(size: 13))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                
                Spacer()
                
                Text("\(count)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(ThemeManager.Colors.primaryText)
                    .monospacedDigit()
                
                Text("(\(Int(percentage))%)")
                    .font(.system(size: 11))
                    .foregroundColor(ThemeManager.Colors.secondaryText)
                    .monospacedDigit()
                    .frame(width: 45, alignment: .trailing)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(ThemeManager.Colors.tertiaryBackground)
                        .frame(height: 4)
                        .cornerRadius(2)
                    
                    Rectangle()
                        .fill(ThemeManager.Colors.accent)
                        .frame(width: geometry.size.width * (percentage / 100), height: 4)
                        .cornerRadius(2)
                }
            }
            .frame(height: 4)
        }
    }
}
