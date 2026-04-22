import Foundation
import SwiftUI

struct APIConfig {
    // 默认API配置
    private static let defaultConfigs = [
        APIEndpoint(
            id: 1,
            name: "接口1",
            baseURL: "https://api.ake999.com/api/dsp",
            clientId: "202037544",
            clientSecretKey: "32E6FCAACDB69E86E9799A5AEE5BFA85A6043E82DAE512714B"
        ),
        APIEndpoint(
            id: 2,
            name: "接口2", 
            baseURL: "https://api.aketest.site/api/dsp",
            clientId: "202037544",
            clientSecretKey: "32E6FCAACDB69E86E9799A5AEE5BFA85A6043E82DAE512714B"
        )
    ]
    
    // 获取当前选中的API配置
    static var currentConfig: APIEndpoint {
        let selectedEndpointId = UserDefaults.standard.integer(forKey: "selectedAPIEndpoint")
        let customClientId = UserDefaults.standard.string(forKey: "customClientId")
        let customSecretKey = UserDefaults.standard.string(forKey: "customSecretKey")
        
        // 如果没有选择，默认使用接口2
        let endpointId = selectedEndpointId == 0 ? 2 : selectedEndpointId
        
        if let defaultConfig = defaultConfigs.first(where: { $0.id == endpointId }) {
            // 如果用户有自定义配置，则使用自定义的
            if let customId = customClientId, !customId.isEmpty,
               let customSecret = customSecretKey, !customSecret.isEmpty {
                return APIEndpoint(
                    id: defaultConfig.id,
                    name: defaultConfig.name,
                    baseURL: defaultConfig.baseURL,
                    clientId: customId,
                    clientSecretKey: customSecret
                )
            } else {
                return defaultConfig
            }
        }
        
        // fallback到默认配置
        return defaultConfigs[1]
    }
    
    // 获取所有可用的API端点
    static var availableEndpoints: [APIEndpoint] {
        return defaultConfigs
    }
    
    // 获取完整API URL的方法
    static func getParseURL(for videoURL: String) -> String {
        let config = currentConfig
        return "\(config.baseURL)/\(config.clientSecretKey)/\(config.clientId)/?url=\(videoURL)"
    }
    
    // 重置到默认配置
    static func resetToDefault() {
        UserDefaults.standard.removeObject(forKey: "customClientId")
        UserDefaults.standard.removeObject(forKey: "customSecretKey")
        UserDefaults.standard.set(2, forKey: "selectedAPIEndpoint") // 默认选择接口2
    }
}

// API端点结构
struct APIEndpoint: Identifiable {
    let id: Int
    let name: String
    let baseURL: String
    let clientId: String
    let clientSecretKey: String
} 