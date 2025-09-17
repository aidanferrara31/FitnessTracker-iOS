import Foundation
import CoreData
import SwiftUI
import UIKit

@Observable
class SocialSharingService {
    private let context: NSManagedObjectContext
    private(set) var isSharing = false
    private(set) var shareHistory: [SharedWorkout] = []
    private(set) var error: ShareResult.ShareError?
    
    static let shared = SocialSharingService(context: PersistenceController.shared.container.viewContext)
    
    init(context: NSManagedObjectContext) {
        self.context = context
        loadShareHistory()
    }
    
    // MARK: - Share History Management
    
    private func loadShareHistory() {
        let request: NSFetchRequest<SharedWorkout> = SharedWorkout.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \SharedWorkout.createdAt, ascending: false)]
        request.fetchLimit = 50 // Limit to recent shares
        
        do {
            shareHistory = try context.fetch(request)
        } catch {
            print("Error loading share history: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Main Sharing Methods
    
    @MainActor
    func shareWorkout(
        _ session: WorkoutSession,
        options: ShareOptions = ShareOptions(),
        from viewController: UIViewController? = nil
    ) async -> ShareResult {
        isSharing = true
        error = nil
        
        let content = ShareContentBuilder.buildWorkoutShare(session: session, options: options)
        let result = await performShare(content: content, options: options, from: viewController)
        
        // Save share record
        if result.success {
            saveShareRecord(content: content, result: result)
        }
        
        isSharing = false
        return result
    }
    
    @MainActor
    func shareRoutine(
        _ routine: Routine,
        options: ShareOptions = ShareOptions(),
        from viewController: UIViewController? = nil
    ) async -> ShareResult {
        isSharing = true
        error = nil
        
        let content = ShareContentBuilder.buildRoutineShare(routine: routine, options: options)
        let result = await performShare(content: content, options: options, from: viewController)
        
        if result.success {
            saveShareRecord(content: content, result: result)
        }
        
        isSharing = false
        return result
    }
    
    @MainActor
    func shareAchievement(
        _ achievement: Achievement,
        options: ShareOptions = ShareOptions(),
        from viewController: UIViewController? = nil
    ) async -> ShareResult {
        isSharing = true
        error = nil
        
        let content = ShareContentBuilder.buildAchievementShare(achievement: achievement, options: options)
        let result = await performShare(content: content, options: options, from: viewController)
        
        if result.success {
            saveShareRecord(content: content, result: result)
        }
        
        isSharing = false
        return result
    }
    
    @MainActor
    func shareTemplate(
        _ template: WorkoutTemplate,
        options: ShareOptions = ShareOptions(),
        from viewController: UIViewController? = nil
    ) async -> ShareResult {
        isSharing = true
        error = nil
        
        let content = TemplateShareContent(template: template, options: options)
        let result = await performShare(content: content, options: options, from: viewController)
        
        if result.success {
            saveShareRecord(content: content, result: result)
        }
        
        isSharing = false
        return result
    }
    
    // MARK: - Core Sharing Logic
    
    @MainActor
    private func performShare(
        content: ShareableContent,
        options: ShareOptions,
        from viewController: UIViewController?
    ) async -> ShareResult {
        
        switch options.platform {
        case .native:
            return await shareViaSystem(content: content, options: options, from: viewController)
        case .messages:
            return shareViaMessages(content: content, options: options)
        case .mail:
            return shareViaMail(content: content, options: options)
        case .instagram:
            return await shareViaInstagram(content: content, options: options)
        case .twitter:
            return shareViaTwitter(content: content, options: options)
        case .facebook:
            return await shareViaFacebook(content: content, options: options)
        case .snapchat:
            return await shareViaSnapchat(content: content, options: options)
        case .copy:
            return copyToClipboard(content: content, options: options)
        case .more:
            return await shareViaSystem(content: content, options: options, from: viewController)
        }
    }
    
    // MARK: - Platform-Specific Sharing
    
    @MainActor
    private func shareViaSystem(
        content: ShareableContent,
        options: ShareOptions,
        from viewController: UIViewController?
    ) async -> ShareResult {
        
        return await withCheckedContinuation { continuation in
            let shareText = buildShareText(content: content, options: options)
            var activityItems: [Any] = [shareText]
            
            // Add image if requested and available
            if options.includeImage, let image = generateShareImage(for: content) {
                activityItems.append(image)
            }
            
            let activityVC = UIActivityViewController(
                activityItems: activityItems,
                applicationActivities: nil
            )
            
            activityVC.completionWithItemsHandler = { activityType, completed, returnedItems, error in
                if let error = error {
                    continuation.resume(returning: ShareResult(
                        success: false,
                        platform: .native,
                        shareId: nil,
                        shareURL: nil,
                        error: .unknownError(error.localizedDescription),
                        timestamp: Date()
                    ))
                } else if completed {
                    continuation.resume(returning: ShareResult(
                        success: true,
                        platform: .native,
                        shareId: UUID(),
                        shareURL: nil,
                        error: nil,
                        timestamp: Date()
                    ))
                } else {
                    continuation.resume(returning: ShareResult(
                        success: false,
                        platform: .native,
                        shareId: nil,
                        shareURL: nil,
                        error: .userCancelled,
                        timestamp: Date()
                    ))
                }
            }
            
            // Present the share sheet
            if let viewController = viewController {
                viewController.present(activityVC, animated: true)
            } else if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                      let window = windowScene.windows.first,
                      let rootViewController = window.rootViewController {
                rootViewController.present(activityVC, animated: true)
            } else {
                continuation.resume(returning: ShareResult(
                    success: false,
                    platform: .native,
                    shareId: nil,
                    shareURL: nil,
                    error: .platformUnavailable,
                    timestamp: Date()
                ))
            }
        }
    }
    
    @MainActor
    private func shareViaMessages(content: ShareableContent, options: ShareOptions) -> ShareResult {
        let shareText = buildShareText(content: content, options: options)
        
        if let url = URL(string: "sms:?body=\(shareText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                return ShareResult(success: true, platform: .messages, shareId: UUID(), shareURL: nil, error: nil, timestamp: Date())
            }
        }
        
        return ShareResult(success: false, platform: .messages, shareId: nil, shareURL: nil, error: .platformUnavailable, timestamp: Date())
    }
    
    @MainActor
    private func shareViaMail(content: ShareableContent, options: ShareOptions) -> ShareResult {
        let shareText = buildShareText(content: content, options: options)
        let subject = content.shareTitle.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let body = shareText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        
        if let url = URL(string: "mailto:?subject=\(subject)&body=\(body)") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                return ShareResult(success: true, platform: .mail, shareId: UUID(), shareURL: nil, error: nil, timestamp: Date())
            }
        }
        
        return ShareResult(success: false, platform: .mail, shareId: nil, shareURL: nil, error: .platformUnavailable, timestamp: Date())
    }
    
    @MainActor
    private func shareViaInstagram(content: ShareableContent, options: ShareOptions) async -> ShareResult {
        // Instagram Stories sharing would require special implementation
        // For now, fall back to system share
        return await shareViaSystem(content: content, options: options, from: nil)
    }
    
    @MainActor
    private func shareViaTwitter(content: ShareableContent, options: ShareOptions) -> ShareResult {
        let shareText = buildShareText(content: content, options: options)
        let tweetText = shareText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        
        if let url = URL(string: "twitter://post?message=\(tweetText)") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                return ShareResult(success: true, platform: .twitter, shareId: UUID(), shareURL: nil, error: nil, timestamp: Date())
            }
        }
        
        // Fall back to web Twitter
        if let url = URL(string: "https://twitter.com/intent/tweet?text=\(tweetText)") {
            UIApplication.shared.open(url)
            return ShareResult(success: true, platform: .twitter, shareId: UUID(), shareURL: nil, error: nil, timestamp: Date())
        }
        
        return ShareResult(success: false, platform: .twitter, shareId: nil, shareURL: nil, error: .platformUnavailable, timestamp: Date())
    }
    
    @MainActor
    private func shareViaFacebook(content: ShareableContent, options: ShareOptions) async -> ShareResult {
        // Facebook sharing would require FB SDK integration
        // For now, fall back to system share
        return await shareViaSystem(content: content, options: options, from: nil)
    }
    
    @MainActor
    private func shareViaSnapchat(content: ShareableContent, options: ShareOptions) async -> ShareResult {
        // Snapchat sharing would require Snap Kit SDK
        // For now, fall back to system share
        return await shareViaSystem(content: content, options: options, from: nil)
    }
    
    @MainActor
    private func copyToClipboard(content: ShareableContent, options: ShareOptions) -> ShareResult {
        let shareText = buildShareText(content: content, options: options)
        UIPasteboard.general.string = shareText
        
        return ShareResult(success: true, platform: .copy, shareId: UUID(), shareURL: nil, error: nil, timestamp: Date())
    }
    
    // MARK: - Content Generation
    
    private func buildShareText(content: ShareableContent, options: ShareOptions) -> String {
        var text = ""
        
        // Add custom message if provided
        if let customMessage = options.customMessage, !customMessage.isEmpty {
            text += customMessage + "\n\n"
        }
        
        // Add title and description
        text += content.shareTitle
        if !content.shareDescription.isEmpty {
            text += "\n\n" + content.shareDescription
        }
        
        // Add statistics if requested
        if options.includeStats {
            text += "\n\n" + buildStatsText(for: content)
        }
        
        // Add hashtags if requested
        if options.includeHashtags && !content.shareHashtags.isEmpty {
            text += "\n\n" + content.shareHashtags.joined(separator: " ")
        }
        
        return text
    }
    
    private func buildStatsText(for content: ShareableContent) -> String {
        let data = content.shareData
        var stats: [String] = []
        
        switch content.shareType {
        case .workout:
            if let duration = data["duration"] as? Int {
                stats.append("⏱️ Duration: \(duration / 60)m")
            }
            if let exercises = data["exerciseCount"] as? Int {
                stats.append("🏋️ Exercises: \(exercises)")
            }
            
        case .routine:
            if let duration = data["duration"] as? Int {
                stats.append("⏱️ Duration: \(duration)m")
            }
            if let exercises = data["exerciseCount"] as? Int {
                stats.append("🏋️ Exercises: \(exercises)")
            }
            if let difficulty = data["difficulty"] as? String {
                stats.append("📊 Difficulty: \(difficulty.capitalized)")
            }
            
        case .achievement:
            if let points = data["points"] as? Int {
                stats.append("⭐ Points: \(points)")
            }
            
        case .template:
            if let category = data["category"] as? String {
                stats.append("🎯 Category: \(category)")
            }
            if let duration = data["duration"] as? Int {
                stats.append("⏱️ Duration: \(duration)m")
            }
            
        default:
            break
        }
        
        return stats.joined(separator: "\n")
    }
    
    private func generateShareImage(for content: ShareableContent) -> UIImage? {
        // TODO: Implement share image generation
        // This would create custom graphics for different content types
        return nil
    }
    
    // MARK: - Data Persistence
    
    private func saveShareRecord(content: ShareableContent, result: ShareResult) {
        guard result.success else { return }
        
        let sharedWorkout = SharedWorkout(context: context)
        sharedWorkout.id = result.shareId
        sharedWorkout.type = content.shareType
        sharedWorkout.title = content.shareTitle
        sharedWorkout.shareDescription = content.shareDescription
        sharedWorkout.shareData = content.shareData
        sharedWorkout.sharePlatform = result.platform
        sharedWorkout.shareURL = result.shareURL
        sharedWorkout.viewCount = 0
        sharedWorkout.likeCount = 0
        sharedWorkout.isPublic = true
        sharedWorkout.createdAt = result.timestamp
        
        do {
            try context.save()
            loadShareHistory() // Refresh history
        } catch {
            print("Error saving share record: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Analytics
    
    func getShareAnalytics(timeFrame: AnalyticsTimeFrame = .month) -> ShareAnalyticsData {
        let dateRange = timeFrame.dateRange
        let filteredShares = shareHistory.filter { share in
            guard let createdAt = share.createdAt else { return false }
            return dateRange.contains(createdAt)
        }
        
        var sharesByType: [ShareType: Int] = [:]
        var sharesByPlatform: [SharePlatform: Int] = [:]
        
        for share in filteredShares {
            sharesByType[share.type, default: 0] += 1
            sharesByPlatform[share.sharePlatform, default: 0] += 1
        }
        
        let totalViews = filteredShares.reduce(0) { $0 + $1.viewCount }
        let totalLikes = filteredShares.reduce(0) { $0 + $1.likeCount }
        
        return ShareAnalyticsData(
            totalShares: filteredShares.count,
            sharesByType: sharesByType,
            sharesByPlatform: sharesByPlatform,
            totalViews: Int(totalViews),
            totalLikes: Int(totalLikes),
            timeFrame: timeFrame
        )
    }
}

// MARK: - Supporting Types

struct ShareAnalyticsData {
    let totalShares: Int
    let sharesByType: [ShareType: Int]
    let sharesByPlatform: [SharePlatform: Int]
    let totalViews: Int
    let totalLikes: Int
    let timeFrame: AnalyticsTimeFrame
    
    var averageEngagement: Double {
        guard totalShares > 0 else { return 0 }
        return Double(totalLikes) / Double(totalViews)
    }
    
    var mostPopularType: ShareType? {
        return sharesByType.max(by: { $0.value < $1.value })?.key
    }
    
    var mostPopularPlatform: SharePlatform? {
        return sharesByPlatform.max(by: { $0.value < $1.value })?.key
    }
}

// Template Share Content Implementation
private struct TemplateShareContent: ShareableContent {
    let template: WorkoutTemplate
    let options: ShareOptions
    
    var shareTitle: String {
        "🏋️ Check out this workout template!"
    }
    
    var shareDescription: String {
        "Try my \(template.safeName) template"
    }
    
    var shareHashtags: [String] {
        ["#WorkoutTemplate", "#FitnessTemplate", "#GetFit"]
    }
    
    var shareData: [String: Any] {
        [
            "templateId": template.id?.uuidString ?? "",
            "name": template.safeName,
            "category": template.templateCategory.rawValue,
            "difficulty": template.difficulty.rawValue,
            "duration": template.estimatedDuration,
            "exerciseCount": template.exerciseCount
        ]
    }
    
    var shareType: ShareType {
        .template
    }
}
