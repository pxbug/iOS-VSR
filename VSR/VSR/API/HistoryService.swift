import Foundation

class HistoryService: ObservableObject {
    @Published var historyRecords: [HistoryRecord] = []
    
    private let userDefaults = UserDefaults.standard
    private let historyKey = "parse_history"
    private let maxHistoryCount = 100 // 最多保存100条历史记录
    
    init() {
        loadHistory()
    }
    
    // 添加历史记录
    func addRecord(originalURL: String, parseResult: VideoParseResult) {
        let newRecord = HistoryRecord(originalURL: originalURL, parseResult: parseResult)
        
        // 检查是否已存在相同URL的记录，如果存在则删除旧的
        historyRecords.removeAll { $0.originalURL == originalURL }
        
        // 添加新记录到开头
        historyRecords.insert(newRecord, at: 0)
        
        // 限制历史记录数量
        if historyRecords.count > maxHistoryCount {
            historyRecords = Array(historyRecords.prefix(maxHistoryCount))
        }
        
        saveHistory()
    }
    
    // 删除历史记录
    func deleteRecord(at offsets: IndexSet) {
        historyRecords.remove(atOffsets: offsets)
        saveHistory()
    }
    
    // 删除单个记录
    func deleteRecord(_ record: HistoryRecord) {
        historyRecords.removeAll { $0.id == record.id }
        saveHistory()
    }
    
    // 清空所有历史记录
    func clearAllHistory() {
        historyRecords.removeAll()
        saveHistory()
    }
    
    // 保存历史记录到本地
    private func saveHistory() {
        do {
            let data = try JSONEncoder().encode(historyRecords)
            userDefaults.set(data, forKey: historyKey)
        } catch {
            print("保存历史记录失败: \(error)")
        }
    }
    
    // 从本地加载历史记录
    private func loadHistory() {
        guard let data = userDefaults.data(forKey: historyKey) else {
            return
        }
        
        do {
            historyRecords = try JSONDecoder().decode([HistoryRecord].self, from: data)
        } catch {
            print("加载历史记录失败: \(error)")
            // 如果解码失败，清空历史记录
            historyRecords = []
        }
    }
    
    // 搜索历史记录
    func searchHistory(keyword: String) -> [HistoryRecord] {
        if keyword.isEmpty {
            return historyRecords
        }
        
        return historyRecords.filter { record in
            // 搜索标题、URL
            let titleMatch = record.parseResult.title?.localizedCaseInsensitiveContains(keyword) ?? false
            let urlMatch = record.originalURL.localizedCaseInsensitiveContains(keyword)
            
            return titleMatch || urlMatch
        }
    }
} 