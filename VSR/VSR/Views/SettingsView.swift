//
//  SettingsView.swift
//  VSR
//
//  Created by YunZhi Net Co.,Ltd on 2025/8/31.
//

import SwiftUI
import UIKit

struct SettingsView: View {
    @State private var showingPrivacyPolicy = false
    @State private var showingTermsOfService = false
    @State private var showingCopyAlert = false
    @State private var showingResetAlert = false
    @State private var showingAPIConfig = false
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = true
    
    var body: some View {
        NavigationView {
            List {
                // 应用信息区域
                Section {
                    AppInfoRow()
                }
                
                // 权限设置
                Section("权限管理") {
                    SettingActionRow(
                        icon: "photo.on.rectangle",
                        title: "相册权限",
                        subtitle: "允许保存图片和视频到相册"
                    ) {
                        openAppSettings()
                    }
                    
                    SettingActionRow(
                        icon: "network",
                        title: "网络权限", 
                        subtitle: "允许访问网络下载内容"
                    ) {
                        openAppSettings()
                    }
                }
                
                // 应用设置
                Section("应用设置") {
                    SettingActionRow(
                        icon: "arrow.clockwise.circle",
                        title: "重置引导页",
                        subtitle: "再次查看应用引导页"
                    ) {
                        resetOnboarding()
                    }
                }
                
                // API配置
                Section("API配置") {
                    SettingActionRow(
                        icon: "gear.circle",
                        title: "接口配置",
                        subtitle: "选择和配置解析接口"
                    ) {
                        showingAPIConfig = true
                    }
                }
                
                // 联系我们
                Section("联系我们") {
                    SettingActionRow(
                        icon: "paperplane.fill",
                        title: "Telegram",
                        subtitle: "@iTroll888"
                    ) {
                        openTelegram()
                    }
                    
                    SettingActionRow(
                        icon: "envelope.fill",
                        title: "电子邮箱",
                        subtitle: "iTroll@qq.com"
                    ) {
                        copyEmail()
                    }
                }
                
                // 法律信息
                Section("法律信息") {
                    SettingActionRow(
                        icon: "doc.text",
                        title: "隐私政策",
                        subtitle: "了解我们如何保护您的隐私"
                    ) {
                        showingPrivacyPolicy = true
                    }
                    
                    SettingActionRow(
                        icon: "doc.plaintext",
                        title: "服务条款",
                        subtitle: "使用条款和服务协议"
                    ) {
                        showingTermsOfService = true
                    }
                }
                
                // 版本信息
                Section {
                    VStack(spacing: 8) {
                        Text("版本 1.0.0")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("© 2025 YunZhi Net Co.,Ltd")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingPrivacyPolicy) {
            PrivacyPolicyView()
        }
        .sheet(isPresented: $showingTermsOfService) {
            TermsOfServiceView()
        }
        .sheet(isPresented: $showingAPIConfig) {
            APIConfigView()
        }
        .alert("复制成功", isPresented: $showingCopyAlert) {
            Button("确定") { }
        } message: {
            Text("邮箱地址已复制到剪贴板")
        }
        .alert("重置引导页", isPresented: $showingResetAlert) {
            Button("取消", role: .cancel) { }
            Button("确定", role: .destructive) {
                // 重置引导页标记
                hasSeenOnboarding = false
                
                // 显示成功提示
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    // 重启应用以显示引导页
                    exit(0)
                }
            }
        } message: {
            Text("重置后，下次启动应用将显示引导页。应用将立即重启，是否继续？")
        }
    }
    
    // MARK: - 私有方法
    
    private func openAppSettings() {
        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
            if UIApplication.shared.canOpenURL(settingsUrl) {
                UIApplication.shared.open(settingsUrl)
            }
        }
    }
    
    private func openTelegram() {
        let username = "iTroll888"
        if let url = URL(string: "tg://resolve?domain=\(username)") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else if let webURL = URL(string: "https://t.me/\(username)") {
                UIApplication.shared.open(webURL)
            }
        }
    }
    
    private func copyEmail() {
        UIPasteboard.general.string = "iTroll@qq.com"
        showingCopyAlert = true
    }
    
    private func resetOnboarding() {
        showingResetAlert = true
    }
}

// MARK: - 应用信息行
struct AppInfoRow: View {
    var body: some View {
        HStack(spacing: 16) {
            // 应用图标
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(
                    gradient: Gradient(colors: [Color.blue, Color.purple]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 60, height: 60)
                .overlay(
                    Text("VSR")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text("短视频去水印")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("简单易用的视频解析工具")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("支持抖音、快手等主流平台")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// MARK: - 设置操作行
struct SettingActionRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.blue)
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle()) // 确保整个区域可点击
        }
        .buttonStyle(PlainButtonStyle())
    }
}



// MARK: - 隐私政策视图
struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Group {
                        Text("隐私政策")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .padding(.bottom, 8)
                        
                        Text("最后更新日期：2025年9月1日")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.bottom, 16)
                        
                        Text("感谢您使用我们的应用。本隐私政策旨在向您说明我们如何收集、使用、存储和保护您的个人信息。请仔细阅读以下内容，了解我们的数据处理实践。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "1. 信息收集")
                        
                        Text("我们可能收集以下类型的信息：")
                            .padding(.bottom, 4)
                        
                        BulletPoint(text: "设备信息：包括设备型号、操作系统版本、唯一设备标识符等。")
                        BulletPoint(text: "使用数据：包括您如何使用我们的应用、访问时间和使用的功能等。")
                        BulletPoint(text: "网络数据：包括您输入的视频链接等。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "2. 信息使用")
                        
                        Text("我们使用收集的信息用于：")
                            .padding(.bottom, 4)
                        
                        BulletPoint(text: "提供、维护和改进我们的服务。")
                        BulletPoint(text: "开发新功能和服务。")
                        BulletPoint(text: "理解用户如何使用我们的应用。")
                        BulletPoint(text: "诊断技术问题和优化应用性能。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "3. 信息共享")
                        
                        Text("我们不会出售您的个人信息。我们可能在以下情况下共享您的信息：")
                            .padding(.bottom, 4)
                        
                        BulletPoint(text: "根据法律要求，如法院命令或传票。")
                        BulletPoint(text: "保护我们的权利、财产或安全，以及我们的用户或公众的权利、财产或安全。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "4. 数据安全")
                        
                        Text("我们采取合理的措施保护您的个人信息不被未经授权的访问、使用或披露。然而，没有任何网络、存储或数据传输方法是100%安全的。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "5. 您的权利")
                        
                        Text("根据适用的数据保护法律，您可能有权：")
                            .padding(.bottom, 4)
                        
                        BulletPoint(text: "访问您的个人信息。")
                        BulletPoint(text: "更正不准确的个人信息。")
                        BulletPoint(text: "删除您的个人信息。")
                        BulletPoint(text: "限制或反对处理您的个人信息。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "6. 儿童隐私")
                        
                        Text("我们的服务不面向13岁以下的儿童。我们不会故意收集13岁以下儿童的个人信息。如果您发现我们可能收集了13岁以下儿童的个人信息，请联系我们，我们将立即采取措施删除这些信息。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "7. 隐私政策变更")
                        
                        Text("我们可能会不时更新本隐私政策。我们会通过在应用中发布新的隐私政策来通知您任何变更。建议您定期查看本政策以了解任何变更。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "8. 联系我们")
                        
                        Text("如果您对本隐私政策有任何疑问或建议，请通过以下方式联系我们：")
                            .padding(.bottom, 4)
                        
                        Text("Telegram: @iTroll888")
                            .padding(.bottom, 2)
                        
                        Text("电子邮箱: iTroll@qq.com")
                            .padding(.bottom, 16)
                    }
                }
                .padding()
            }
            .navigationBarTitle("隐私政策", displayMode: .inline)
            .navigationBarItems(trailing: Button("关闭") {
                dismiss()
            })
        }
    }
}

// MARK: - 服务条款视图
struct TermsOfServiceView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Group {
                        Text("服务条款")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .padding(.bottom, 8)
                        
                        Text("最后更新日期：2025年9月1日")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.bottom, 16)
                        
                        Text("欢迎使用我们的应用。请仔细阅读以下条款和条件，它们规定了您使用我们应用的法律协议。通过访问或使用我们的应用，您同意接受这些条款的约束。如果您不同意这些条款，请勿使用我们的应用。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "1. 服务描述")
                        
                        Text("我们的应用提供视频无水印解析服务，允许用户从支持的平台获取无水印视频。我们保留随时修改、暂停或终止服务的权利，恕不另行通知。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "2. 用户责任")
                        
                        Text("使用我们的应用时，您同意：")
                            .padding(.bottom, 4)
                        
                        BulletPoint(text: "遵守所有适用的法律和法规。")
                        BulletPoint(text: "尊重他人的知识产权和隐私权。")
                        BulletPoint(text: "不将我们的服务用于任何非法或未经授权的目的。")
                        BulletPoint(text: "不尝试干扰或破坏我们服务的安全性。")
                    }
                    .padding(.bottom, 8)
                    
                    Group {
                        SectionTitle(title: "3. 知识产权")
                        
                        Text("我们的应用及其内容（包括但不限于文本、图形、徽标、图标和软件）受版权、商标和其他知识产权法律保护。您不得复制、修改、分发、出售或租赁我们应用的任何部分。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "4. 免责声明")
                        
                        Text("我们的应用按「现状」和「可用」的基础提供，不提供任何形式的保证，无论是明示的还是暗示的。我们不保证服务将不间断、及时、安全或无错误，也不保证结果将准确或可靠。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "5. 责任限制")
                        
                        Text("在法律允许的最大范围内，我们对因使用或无法使用我们的服务而导致的任何直接、间接、附带、特殊、惩罚性或后果性损害不承担责任。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "6. 第三方内容")
                        
                        Text("我们的应用可能包含第三方网站或服务的链接。我们不控制这些网站或服务的内容或做法，也不对其负责。您应自行承担使用这些第三方网站或服务的风险。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "7. 终止")
                        
                        Text("我们保留因任何原因随时终止或暂停您访问我们服务的权利，恕不另行通知，包括但不限于您违反这些条款。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "8. 条款变更")
                        
                        Text("我们可能会不时修改这些服务条款。修改后的条款将在我们的应用中发布。您继续使用我们的服务将视为您接受修改后的条款。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "9. 适用法律")
                        
                        Text("这些条款应受中华人民共和国法律管辖并按其解释，不考虑法律冲突原则。")
                            .padding(.bottom, 8)
                    }
                    
                    Group {
                        SectionTitle(title: "10. 联系我们")
                        
                        Text("如果您对这些服务条款有任何疑问或建议，请通过以下方式联系我们：")
                            .padding(.bottom, 4)
                        
                        Text("Telegram: @iTroll888")
                            .padding(.bottom, 2)
                        
                        Text("电子邮箱: iTroll@qq.com")
                            .padding(.bottom, 16)
                    }
                }
                .padding()
            }
            .navigationBarTitle("服务条款", displayMode: .inline)
            .navigationBarItems(trailing: Button("关闭") {
                dismiss()
            })
        }
    }
}

// MARK: - 小节标题组件
struct SectionTitle: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.headline)
            .fontWeight(.bold)
            .padding(.vertical, 8)
    }
}

// MARK: - 项目符号组件
struct BulletPoint: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•")
                .font(.body)
            
            Text(text)
                .font(.body)
        }
    }
}

// MARK: - API配置视图
struct APIConfigView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedEndpointId: Int = UserDefaults.standard.integer(forKey: "selectedAPIEndpoint") == 0 ? 2 : UserDefaults.standard.integer(forKey: "selectedAPIEndpoint")
    @State private var customClientId: String = UserDefaults.standard.string(forKey: "customClientId") ?? ""
    @State private var customSecretKey: String = UserDefaults.standard.string(forKey: "customSecretKey") ?? ""
    @State private var showingResetAlert = false
    @State private var showingSaveAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                // 获取API密钥公告
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(.blue)
                                .font(.system(size: 16))
                            Text("获取API接口密钥")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("请前往以下网站获取您的接口ID和接口密钥：")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("1.")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.blue)
                                    Link("https://api.ake999.com", destination: URL(string: "https://api.ake999.com")!)
                                        .font(.system(size: 14))
                                }
                                
                                HStack {
                                    Text("2.")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.blue)
                                    Link("https://api.aketest.site", destination: URL(string: "https://api.aketest.site")!)
                                        .font(.system(size: 14))
                                }
                            }
                            
                            Text("注意：必须填写完整的接口ID和接口密钥才能保存配置，只有重置时才能使用默认配置。")
                                .font(.system(size: 12))
                                .foregroundColor(.orange)
                                .padding(.top, 4)
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("重要说明")
                }
                
                // 接口选择
                Section("选择API接口") {
                    ForEach(APIConfig.availableEndpoints) { endpoint in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(endpoint.name)
                                    .font(.system(size: 16, weight: .medium))
                                
                                Text(endpoint.baseURL)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if selectedEndpointId == endpoint.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.system(size: 16))
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedEndpointId = endpoint.id
                        }
                    }
                }
                
                // 接口配置（必填）
                Section("接口配置（必填）") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("请输入您从上述网站获取的接口ID和接口密钥")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("接口ID *")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            TextField("请输入接口ID", text: $customClientId)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("接口密钥 *")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                            
                            TextField("请输入接口密钥", text: $customSecretKey)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                        }
                        
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                                .font(.system(size: 12))
                            Text("带 * 号的字段为必填项")
                                .font(.system(size: 12))
                                .foregroundColor(.orange)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.vertical, 8)
                }
                
                // 当前配置信息
                Section("当前配置") {
                    let currentConfig = getCurrentConfig()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("当前接口:")
                                .font(.system(size: 14, weight: .medium))
                            Spacer()
                            Text(currentConfig.name)
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("接口地址:")
                                .font(.system(size: 14, weight: .medium))
                            Spacer()
                            Text(currentConfig.baseURL)
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.trailing)
                        }
                        
                        HStack {
                            Text("接口ID:")
                                .font(.system(size: 14, weight: .medium))
                            Spacer()
                            Text(currentConfig.clientId)
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("使用状态:")
                                .font(.system(size: 14, weight: .medium))
                            Spacer()
                            Text(isUsingCustomConfig() ? "自定义配置" : "默认配置")
                                .font(.system(size: 12))
                                .foregroundColor(isUsingCustomConfig() ? .orange : .blue)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // 保存配置按钮
                Button(action: saveConfiguration) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.white)
                        Text("保存配置")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.blue)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
                
                // 重置为默认按钮
                Button(action: {
                    showingResetAlert = true
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise.circle")
                            .foregroundColor(.white)
                        Text("重置为默认")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.orange)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
            }
            .navigationTitle("API配置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
        }
        .alert("重置配置", isPresented: $showingResetAlert) {
            Button("取消", role: .cancel) { }
            Button("重置", role: .destructive) {
                resetToDefault()
            }
        } message: {
            Text("确定要重置为默认配置吗？这将清除您的自定义设置，并使用内置的默认接口ID和密钥。")
        }
        .alert("保存成功", isPresented: $showingSaveAlert) {
            Button("确定") { }
        } message: {
            Text("API配置已保存，新配置将在下次解析时生效。")
        }
        .alert("错误", isPresented: $showingErrorAlert) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func getCurrentConfig() -> APIEndpoint {
        if let defaultConfig = APIConfig.availableEndpoints.first(where: { $0.id == selectedEndpointId }) {
            if !customClientId.isEmpty && !customSecretKey.isEmpty {
                return APIEndpoint(
                    id: defaultConfig.id,
                    name: defaultConfig.name,
                    baseURL: defaultConfig.baseURL,
                    clientId: customClientId,
                    clientSecretKey: customSecretKey
                )
            } else {
                return defaultConfig
            }
        }
        return APIConfig.availableEndpoints[1] // fallback
    }
    
    private func isUsingCustomConfig() -> Bool {
        return !customClientId.isEmpty && !customSecretKey.isEmpty
    }
    
    private func saveConfiguration() {
        if customClientId.isEmpty || customSecretKey.isEmpty {
            errorMessage = "请填写完整的接口ID和接口密钥才能保存配置。\n\n如需使用默认配置，请点击重置为默认按钮。"
            showingErrorAlert = true
            return
        }
        
        UserDefaults.standard.set(selectedEndpointId, forKey: "selectedAPIEndpoint")
        UserDefaults.standard.set(customClientId, forKey: "customClientId")
        UserDefaults.standard.set(customSecretKey, forKey: "customSecretKey")
        
        showingSaveAlert = true
    }
    
    private func resetToDefault() {
        APIConfig.resetToDefault()
        selectedEndpointId = 2
        customClientId = ""
        customSecretKey = ""
        
        // 清除用户自定义的配置
        UserDefaults.standard.removeObject(forKey: "customClientId")
        UserDefaults.standard.removeObject(forKey: "customSecretKey")
        UserDefaults.standard.set(2, forKey: "selectedAPIEndpoint")
        
        showingSaveAlert = true
    }
}

#Preview {
    SettingsView()
} 
