import SwiftUI

struct ShareButton: View {
    let shareAction: () -> Void
    let style: ShareButtonStyle
    
    init(action: @escaping () -> Void, style: ShareButtonStyle = .primary) {
        self.shareAction = action
        self.style = style
    }
    
    var body: some View {
        Button(action: shareAction) {
            HStack(spacing: 8) {
                Image(systemName: "square.and.arrow.up")
                    .font(style.iconFont)
                
                if style.showText {
                    Text("Share")
                        .font(style.textFont)
                        .fontWeight(style.fontWeight)
                }
            }
            .foregroundColor(style.foregroundColor)
            .padding(.horizontal, style.horizontalPadding)
            .padding(.vertical, style.verticalPadding)
            .background(style.backgroundColor)
            .cornerRadius(style.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: style.cornerRadius)
                    .stroke(style.borderColor, lineWidth: style.borderWidth)
            )
        }
    }
}

struct ShareButtonStyle {
    let iconFont: Font
    let textFont: Font
    let fontWeight: Font.Weight
    let foregroundColor: Color
    let backgroundColor: Color
    let borderColor: Color
    let borderWidth: CGFloat
    let horizontalPadding: CGFloat
    let verticalPadding: CGFloat
    let cornerRadius: CGFloat
    let showText: Bool
    
    static let primary = ShareButtonStyle(
        iconFont: .body,
        textFont: .body,
        fontWeight: .medium,
        foregroundColor: .white,
        backgroundColor: .blue,
        borderColor: .clear,
        borderWidth: 0,
        horizontalPadding: 16,
        verticalPadding: 12,
        cornerRadius: 8,
        showText: true
    )
    
    static let secondary = ShareButtonStyle(
        iconFont: .body,
        textFont: .body,
        fontWeight: .medium,
        foregroundColor: .blue,
        backgroundColor: .clear,
        borderColor: .blue,
        borderWidth: 1,
        horizontalPadding: 16,
        verticalPadding: 12,
        cornerRadius: 8,
        showText: true
    )
    
    static let iconOnly = ShareButtonStyle(
        iconFont: .title3,
        textFont: .body,
        fontWeight: .medium,
        foregroundColor: .blue,
        backgroundColor: Color(.systemGray6),
        borderColor: .clear,
        borderWidth: 0,
        horizontalPadding: 12,
        verticalPadding: 12,
        cornerRadius: 8,
        showText: false
    )
    
    static let compact = ShareButtonStyle(
        iconFont: .footnote,
        textFont: .footnote,
        fontWeight: .medium,
        foregroundColor: .blue,
        backgroundColor: Color(.systemGray6),
        borderColor: .clear,
        borderWidth: 0,
        horizontalPadding: 8,
        verticalPadding: 6,
        cornerRadius: 6,
        showText: true
    )
}

struct ShareOptionsView: View {
    @Environment(\.dismiss) private var dismiss
    let shareableContent: ShareableContent
    let onShare: (SharePlatform) -> Void
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Content Preview
                    contentPreview
                    
                    // Share Options
                    shareOptions
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle("Share")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var contentPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preview")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(shareableContent.shareTitle)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(shareableContent.shareDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if !shareableContent.shareHashtags.isEmpty {
                    Text(shareableContent.shareHashtags.joined(separator: " "))
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            .padding(16)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var shareOptions: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Share via")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 16) {
                ForEach(SharePlatform.allCases, id: \.self) { platform in
                    SharePlatformButton(platform: platform) {
                        onShare(platform)
                        dismiss()
                    }
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct SharePlatformButton: View {
    let platform: SharePlatform
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: platform.icon)
                    .font(.title2)
                    .foregroundColor(platform.color)
                
                Text(platform.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
}

struct ShareSuccessView: View {
    @Environment(\.dismiss) private var dismiss
    let platform: SharePlatform
    let shareResult: ShareResult?
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: shareResult?.success == true ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(shareResult?.success == true ? .green : .red)
            
            VStack(spacing: 8) {
                Text(shareResult?.success == true ? "Shared Successfully!" : "Share Failed")
                    .font(.title2)
                    .fontWeight(.bold)
                
                if shareResult?.success == true {
                    Text("Your content has been shared via \(platform.displayName)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                } else if let error = shareResult?.error {
                    Text(error.localizedDescription)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            
            Button("Done") {
                dismiss()
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.blue)
            .cornerRadius(12)
        }
        .padding(40)
    }
}

struct QuickShareMenu: View {
    let shareableContent: ShareableContent
    let onShare: (SharePlatform) async -> ShareResult
    @State private var isSharing = false
    @State private var shareResult: ShareResult?
    @State private var showingResult = false
    
    var body: some View {
        Menu {
            ForEach([SharePlatform.native, .copy, .messages, .mail], id: \.self) { platform in
                Button(action: {
                    Task {
                        await shareVia(platform)
                    }
                }) {
                    Label(platform.displayName, systemImage: platform.icon)
                }
            }
            
            Button(action: {
                // Show full share options
            }) {
                Label("More Options", systemImage: "ellipsis.circle")
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "square.and.arrow.up")
                Image(systemName: "chevron.down")
                    .font(.caption2)
            }
            .foregroundColor(.blue)
        }
        .disabled(isSharing)
        .overlay {
            if isSharing {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                    .scaleEffect(0.8)
            }
        }
        .sheet(isPresented: $showingResult) {
            if let result = shareResult {
                ShareSuccessView(platform: .native, shareResult: result)
            }
        }
    }
    
    private func shareVia(_ platform: SharePlatform) async {
        isSharing = true
        
        // Simulate sharing delay
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        // Create mock result for demo
        shareResult = ShareResult(
            success: true,
            platform: platform,
            shareId: UUID(),
            shareURL: nil,
            error: nil,
            timestamp: Date()
        )
        
        isSharing = false
        showingResult = true
    }
}

// MARK: - Share Analytics View

struct ShareAnalyticsCard: View {
    let analytics: ShareAnalyticsData
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Share Analytics")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 20) {
                AnalyticsMetric(
                    title: "Total Shares",
                    value: "\(analytics.totalShares)",
                    icon: "square.and.arrow.up"
                )
                
                AnalyticsMetric(
                    title: "Views",
                    value: "\(analytics.totalViews)",
                    icon: "eye"
                )
                
                AnalyticsMetric(
                    title: "Likes",
                    value: "\(analytics.totalLikes)",
                    icon: "heart.fill"
                )
            }
            
            if let mostPopular = analytics.mostPopularPlatform {
                HStack {
                    Text("Most Popular Platform:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(mostPopular.displayName)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(mostPopular.color)
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct AnalyticsMetric: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    VStack(spacing: 20) {
        ShareButton(action: {}) 
        ShareButton(action: {}, style: .secondary)
        ShareButton(action: {}, style: .iconOnly)
        ShareButton(action: {}, style: .compact)
    }
    .padding()
}
