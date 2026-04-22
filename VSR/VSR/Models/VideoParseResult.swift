import Foundation

// 视频解析结果模型
struct VideoParseResult: Codable {
    let title: String?
    let cover: String?
    let downloadImage: String?
    let url: String?
    let down: String?
    let images: [String]?
    let bigFile: Bool?
    
    enum CodingKeys: String, CodingKey {
        case title
        case cover
        case downloadImage = "download_image"
        case url
        case down
        case images
        case bigFile = "bigFile"
    }
}

// API响应模型
struct APIResponse: Codable {
    let code: String
    let msg: String?
    let data: VideoParseResult?
    
    // 计算属性，保持向后兼容
    var message: String? {
        return msg
    }
}

// 错误枚举
enum VideoParseError: Error, LocalizedError {
    case invalidURL
    case apiError(String)
    case networkError
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "请输入正确的链接"
        case .apiError(let message):
            return message
        case .networkError:
            return "网络连接失败"
        case .decodingError:
            return "数据解析失败"
        }
    }
} 