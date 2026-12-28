// SPDX-License-Identifier: GPL-3.0-only
import AweCore
import Foundation

/// 推荐/关注/同城的过滤：点赞太少、发布太久的不推。阈值在设置里调，直播不滤。
enum FeedFilter {
    static let onKey = "filter.on"
    static let likesKey = "filter.minLikes"
    static let daysKey = "filter.maxDays"

    static var isOn: Bool { UserDefaults.standard.object(forKey: onKey) as? Bool ?? true }
    /// 最低点赞，0 = 不限
    static var minLikes: Int { UserDefaults.standard.object(forKey: likesKey) as? Int ?? 1000 }
    /// 最多发布多少天，0 = 不限
    static var maxDays: Int { UserDefaults.standard.object(forKey: daysKey) as? Int ?? 30 }

    static func keeps(_ post: Post) -> Bool {
        guard isOn, post.live == nil else { return true }
        if minLikes > 0, post.likes < minLikes { return false }
        // 没拿到发布时间的不误杀
        if maxDays > 0, let published = post.published,
           Date.now.timeIntervalSince(published) > Double(maxDays) * 86400 { return false }
        return true
    }
}
