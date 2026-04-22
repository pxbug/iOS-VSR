import Foundation

class VideoParseService: ObservableObject {
    // 使用配置文件中的API密钥
    private var currentEndpoint: APIEndpoint {
        return APIConfig.currentConfig
    }
    
    @Published var isLoading = false
    @Published var parseResult: VideoParseResult?
    @Published var errorMessage: String?
    
    // 添加历史记录服务
    private let historyService = HistoryService()
    
    func parseVideo(url: String) async {
        print("🚀 开始解析视频: \(url)")
        
        // 清理URL，提取纯链接部分
        let cleanedURL = cleanURL(url)
        print("🧹 清理后的URL: \(cleanedURL)")
        
        // 验证URL格式
        guard isValidURL(cleanedURL) else {
            print("❌ URL格式验证失败: \(cleanedURL)")
            await MainActor.run {
                self.errorMessage = "请输入正确的链接"
            }
            return
        }
        
        print("✅ URL格式验证通过")
        
        await MainActor.run {
            self.isLoading = true
            self.errorMessage = nil
        }
        
        do {
            print("🔄 调用API解析...")
            let result = try await performParseRequest(url: cleanedURL)
            print("✅ API解析成功")
            await MainActor.run {
                self.parseResult = result
                self.isLoading = false
                
                // 保存到历史记录
                self.historyService.addRecord(originalURL: url, parseResult: result)
                print("📝 已保存到历史记录")
            }
        } catch {
            print("❌ API解析失败: \(error)")
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
    
    private func performParseRequest(url: String) async throws -> VideoParseResult {
        let endpoint = currentEndpoint
        let requestURL = "\(endpoint.baseURL)/\(endpoint.clientSecretKey)/\(endpoint.clientId)/?url=\(url)"
        print("🔗 构建的API URL: \(requestURL)")
        
        guard let encodedURL = requestURL.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed),
              let finalURL = URL(string: encodedURL) else {
            print("❌ URL编码或构建失败")
            print("🔍 原始URL: \(requestURL)")
            throw VideoParseError.invalidURL
        }
        
        print("✅ 最终请求URL: \(finalURL)")
        
        var request = URLRequest(url: finalURL)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        print("📤 发送网络请求...")
        print("📍 请求方法: \(request.httpMethod ?? "GET")")
        print("📋 请求头: \(request.allHTTPHeaderFields ?? [:])")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ 无效的HTTP响应")
                throw VideoParseError.networkError
            }
            
            print("📡 HTTP状态码: \(httpResponse.statusCode)")
            print("📊 响应头: \(httpResponse.allHeaderFields)")
            print("📦 响应数据大小: \(data.count) 字节")
            
            // 检查HTTP状态码
            guard httpResponse.statusCode == 200 else {
                print("❌ HTTP状态码不是200: \(httpResponse.statusCode)")
                throw VideoParseError.networkError
            }
            
            // 打印原始响应数据
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📄 原始API响应: \(jsonString)")
            } else {
                print("❌ 无法将响应数据转换为字符串")
                print("🔍 原始数据: \(data)")
            }
            
            // 解析JSON响应
            do {
                let apiResponse = try JSONDecoder().decode(APIResponse.self, from: data)
                print("✅ JSON解析成功")
                print("📋 API响应: code=\(apiResponse.code), message=\(apiResponse.message ?? "无")")
                
                // 检查API状态码
                switch apiResponse.code {
                case "200":
                    guard let result = apiResponse.data else {
                        print("❌ API返回成功但data为空")
                        throw VideoParseError.decodingError
                    }
                    print("🎉 解析成功，返回数据")
                    return result
                case "103":
                    print("❌ API错误103: 请输入正确的链接")
                    throw VideoParseError.apiError("请输入正确的链接")
                case "104":
                    print("❌ API错误104: 接口不存在/暂停使用")
                    throw VideoParseError.apiError("接口不存在/暂停使用")
                case "107":
                    print("❌ API错误107: 数据结构异常")
                    throw VideoParseError.apiError("数据结构异常")
                case "108":
                    print("❌ API错误108: 会员接口不存在")
                    throw VideoParseError.apiError("会员接口不存在")
                case "109":
                    print("❌ API错误109: 接口被系统管理员关闭")
                    throw VideoParseError.apiError("接口被系统管理员关闭")
                case "110":
                    print("❌ API错误110: 次数不足，请升级VIP等级或明天再试")
                    throw VideoParseError.apiError("次数不足，请升级VIP等级或明天再试")
                case "113":
                    print("❌ API错误113: 解析失败")
                    throw VideoParseError.apiError("解析失败")
                case "115":
                    print("❌ API错误115: 会员等级不足")
                    throw VideoParseError.apiError("会员等级不足")
                default:
                    print("❌ 未知API错误: code=\(apiResponse.code), message=\(apiResponse.message ?? "无")")
                    throw VideoParseError.apiError(apiResponse.message ?? "未知错误")
                }
                
            } catch let decodingError as DecodingError {
                print("❌ JSON解析失败: \(decodingError)")
                
                // 详细分析解析错误
                switch decodingError {
                case .keyNotFound(let key, let context):
                    print("🔑 缺少键: \(key.stringValue)")
                    print("📍 位置: \(context.debugDescription)")
                case .typeMismatch(let type, let context):
                    print("🔄 类型不匹配: 期望 \(type), 位置: \(context.debugDescription)")
                case .valueNotFound(let type, let context):
                    print("🔍 值未找到: 类型 \(type), 位置: \(context.debugDescription)")
                case .dataCorrupted(let context):
                    print("💥 数据损坏: \(context.debugDescription)")
                @unknown default:
                    print("❓ 未知解析错误: \(decodingError)")
                }
                
                // 尝试解析为字典来查看实际数据结构
                if let jsonObject = try? JSONSerialization.jsonObject(with: data) {
                    print("🔍 实际JSON结构: \(jsonObject)")
                }
                
                throw VideoParseError.decodingError
            }
            
        } catch {
            print("❌ 网络请求失败: \(error)")
            if let urlError = error as? URLError {
                print("🌐 URL错误代码: \(urlError.code)")
                print("🌐 URL错误描述: \(urlError.localizedDescription)")
            }
            throw error
        }
    }
    
    private func isValidURL(_ string: String) -> Bool {
        print("🔍 验证URL: \(string)")
        guard let url = URL(string: string) else { 
            print("❌ 无法创建URL对象")
            return false 
        }
        let isValid = url.scheme == "http" || url.scheme == "https"
        print("🔍 URL验证结果: \(isValid) (scheme: \(url.scheme ?? "nil"))")
        return isValid
    }
    
    /// 清理URL，提取纯链接部分
    private func cleanURL(_ input: String) -> String {
        print("🧹 开始清理URL: \(input)")
        
        // 使用正则表达式匹配URL
        let urlPattern = #"https?://[^\s\u4e00-\u9fff]+"#
        
        if let regex = try? NSRegularExpression(pattern: urlPattern, options: []),
           let match = regex.firstMatch(in: input, options: [], range: NSRange(location: 0, length: input.count)) {
            
            let urlRange = Range(match.range, in: input)!
            let cleanedURL = String(input[urlRange])
            print("✅ 成功提取URL: \(cleanedURL)")
            return cleanedURL
        }
        
        // 如果没有找到匹配的URL，尝试简单的清理
        let components = input.components(separatedBy: .whitespacesAndNewlines)
        for component in components {
            if component.hasPrefix("http://") || component.hasPrefix("https://") {
                print("✅ 通过分割提取URL: \(component)")
                return component
            }
        }
        
        // 如果都失败了，返回原始输入
        print("⚠️ 无法清理URL，返回原始输入")
        return input
    }
} 