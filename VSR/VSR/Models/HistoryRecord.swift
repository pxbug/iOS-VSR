import Foundation

// 历史记录模型
struct HistoryRecord: Codable, Identifiable {
    let id: UUID
    let originalURL: String
    let parseResult: VideoParseResult
    let parseDate: Date
    
    init(originalURL: String, parseResult: VideoParseResult) {
        self.id = UUID()
        self.originalURL = originalURL
        self.parseResult = parseResult
        self.parseDate = Date()
    }
    
    // 格式化解析日期
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: parseDate)
    }
    
    // 获取简短的URL显示
    var shortURL: String {
        if originalURL.count > 50 {
            return String(originalURL.prefix(50)) + "..."
        }
        return originalURL
    }
    
    // 获取标题，如果没有标题则使用URL
    var displayTitle: String {
        if let title = parseResult.title, !title.isEmpty {
            return title
        }
        return shortURL
    }
} 