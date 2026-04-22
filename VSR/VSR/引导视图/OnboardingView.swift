//
//  OnboardingView.swift
//  VSR
//
//  Created by YunZhi Net Co.,Ltd on 2025/8/31.
//

import SwiftUI

// MARK: - 用户默认设置键
struct UserDefaultsKeys {
    static let hasSeenOnboarding = "hasSeenOnboarding"
}

// MARK: - Color Extension for Hex Support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var showMainApp = false
    @State private var isVisible = false
    @State private var showConfetti = false
    @AppStorage(UserDefaultsKeys.hasSeenOnboarding) private var hasSeenOnboarding = false
    
    // 引导页面数据
    private let onboardingData = [
        OnboardingPage(
            image: "video.badge.plus",
            title: "短视频去水印",
            subtitle: "轻松去除各种短视频平台的水印",
            description: "支持抖音、快手、小红书等主流平台，一键去除水印，让您的视频更加清晰美观"
        ),
        OnboardingPage(
            image: "wand.and.stars",
            title: "一键解析",
            subtitle: "智能识别视频链接",
            description: "只需复制短视频链接，自动识别并解析，无需复杂操作，简单高效"
        ),
        OnboardingPage(
            image: "arrow.down.circle",
            title: "高速下载",
            subtitle: "支持批量下载和处理",
            description: "采用高速下载引擎，快速获取无水印视频和图片，支持批量处理，提高工作效率"
        ),
        OnboardingPage(
            image: "checkmark.shield",
            title: "安全可靠",
            subtitle: "本地处理，保护隐私",
            description: "所有处理都在本地完成，不上传您的视频，确保您的隐私安全，放心使用"
        )
    ]
    
    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.1),
                    Color.purple.opacity(0.1),
                    Color.blue.opacity(0.05)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 页面指示器
                HStack {
                    Spacer()
                                    Button("跳过") {
                    // 标记用户已经看过引导页
                    hasSeenOnboarding = true
                    showMainApp = true
                }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
                .opacity(isVisible ? 1 : 0)
                .offset(y: isVisible ? 0 : -20)
                .animation(.easeOut(duration: 0.8).delay(0.2), value: isVisible)
                
                // 页面内容
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingData.count, id: \.self) { index in
                        OnboardingPageView(page: onboardingData[index])
                            .tag(index)
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .trailing)),
                                removal: .opacity.combined(with: .move(edge: .leading))
                            ))
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.6), value: currentPage)
                
                // 页面指示器圆点
                HStack(spacing: 12) {
                    ForEach(0..<onboardingData.count, id: \.self) { index in
                        if currentPage == index {
                            // 当前页面使用胶囊形状，更长
                            Capsule()
                                .fill(Color(hex: "007AFF"))
                                .frame(width: 24, height: 8)
                                .animation(.easeInOut(duration: 0.3), value: currentPage)
                        } else {
                            // 其他页面使用圆形
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .animation(.easeInOut(duration: 0.3), value: currentPage)
                        }
                    }
                }
                .padding(.bottom, 30)
                .opacity(isVisible ? 1 : 0)
                .offset(y: isVisible ? 0 : 20)
                .animation(.easeOut(duration: 0.8).delay(0.4), value: isVisible)
                
                // 底部按钮
                VStack(spacing: 16) {
                    if currentPage == onboardingData.count - 1 {
                        // 最后一页显示"开始使用"按钮
                        Button(action: {
                            // 立即触发纸屑效果
                            withAnimation(.easeIn(duration: 0.3)) {
                                showConfetti = true
                            }
                            
                            // 延迟进入主应用，让纸屑效果有时间播放
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                // 标记用户已经看过引导页
                                hasSeenOnboarding = true
                                showMainApp = true
                            }
                        }) {
                            Text("开始使用")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(hex: "007AFF"), Color(hex: "5856D6")]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(28)
                        }
                        .padding(.horizontal, 20)
                    } else {
                        // 其他页面显示"下一步"按钮
                        Button(action: {
                            withAnimation {
                                currentPage += 1
                            }
                        }) {
                            Text("下一步")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(hex: "007AFF"), Color(hex: "5856D6")]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(28)
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 50)
                .opacity(isVisible ? 1 : 0)
                .offset(y: isVisible ? 0 : 30)
                .animation(.easeOut(duration: 0.8).delay(0.6), value: isVisible)
            }
            
            // 纸屑效果
            if showConfetti {
                ConfettiView()
                    .allowsHitTesting(false)
            }
        }
        .fullScreenCover(isPresented: $showMainApp) {
            ContentView()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                isVisible = true
            }
        }
    }
}

// 引导页面数据模型
struct OnboardingPage {
    let image: String
    let title: String
    let subtitle: String
    let description: String
}

// 单个引导页面视图
struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var isVisible = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // 图标
            Image(systemName: page.image)
                .font(.system(size: 80, weight: .light))
                                    .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [Color(hex: "007AFF"), Color(hex: "5856D6")]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .padding(.bottom, 20)
                .opacity(isVisible ? 1 : 0)
                .scaleEffect(isVisible ? 1 : 0.5)
                .animation(.easeOut(duration: 0.8).delay(0.1), value: isVisible)
            
            // 标题和副标题
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .opacity(isVisible ? 1 : 0)
                    .offset(y: isVisible ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.3), value: isVisible)
                
                Text(page.subtitle)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(hex: "007AFF"))
                    .multilineTextAlignment(.center)
                    .opacity(isVisible ? 1 : 0)
                    .offset(y: isVisible ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.4), value: isVisible)
            }
            
            // 描述文字
            Text(page.description)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .padding(.horizontal, 40)
                .opacity(isVisible ? 1 : 0)
                .offset(y: isVisible ? 0 : 20)
                .animation(.easeOut(duration: 0.8).delay(0.5), value: isVisible)
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                isVisible = true
            }
        }
    }
}

#Preview {
    OnboardingView()
}

// 纸屑效果视图
struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                ConfettiPiece(particle: particle)
            }
        }
        .onAppear {
            createParticles()
        }
    }
    
    private func createParticles() {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        
        // 从屏幕顶部中心开始，向四周扩散
        let centerX = screenWidth / 2
        
        particles = (0..<100).map { index in
            let angle = Double(index) * 2 * .pi / 100
            let radius = Double.random(in: 50...200)
            let targetX = centerX + cos(angle) * radius
            let targetY = screenHeight + Double.random(in: 50...150)
            
            return ConfettiParticle(
                x: centerX + Double.random(in: -20...20),
                y: -50,
                targetX: targetX,
                targetY: targetY,
                delay: Double.random(in: 0...1.0)
            )
        }
    }
}

// 纸屑粒子数据模型
struct ConfettiParticle: Identifiable {
    let id = UUID()
    var x: Double
    var y: Double
    var targetX: Double
    var targetY: Double
    var rotation: Double = Double.random(in: 0...360)
    var scale: Double = Double.random(in: 0.8...1.8)
    var color: Color = [Color(hex: "007AFF"), Color(hex: "5856D6"), Color(hex: "FF6B6B"), Color(hex: "4ECDC4"), Color(hex: "45B7D1"), Color(hex: "FF9500"), Color(hex: "FFD93D"), Color(hex: "FF8E8E")].randomElement()!
    var shape: ConfettiShape = ConfettiShape.allCases.randomElement()!
    var delay: Double = Double.random(in: 0...0.8)
}

// 纸屑形状枚举
enum ConfettiShape: CaseIterable {
    case circle, square, triangle, star, diamond
}

// 单个纸屑片视图
struct ConfettiPiece: View {
    let particle: ConfettiParticle
    @State private var isAnimating = false
    @State private var wobble = false
    
    var body: some View {
        Group {
            switch particle.shape {
            case .circle:
                Circle()
                    .fill(particle.color)
            case .square:
                Rectangle()
                    .fill(particle.color)
            case .triangle:
                Triangle()
                    .fill(particle.color)
            case .star:
                Star()
                    .fill(particle.color)
            case .diamond:
                Diamond()
                    .fill(particle.color)
            }
        }
        .frame(width: 12, height: 12)
        .scaleEffect(particle.scale)
        .rotationEffect(.degrees(isAnimating ? particle.rotation + 720 : particle.rotation))
        .position(
            x: isAnimating ? particle.targetX : particle.x,
            y: isAnimating ? particle.targetY : particle.y
        )
        .opacity(isAnimating ? 0 : 1)
        .offset(x: wobble ? 2 : -2)
        .animation(
            .easeOut(duration: 3.5)
            .delay(particle.delay),
            value: isAnimating
        )
        .onAppear {
            // 添加轻微的摇摆效果
            withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                wobble = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isAnimating = true
            }
        }
    }
}

// 三角形形状
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// 星形形状
struct Star: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let innerRadius = radius * 0.4
        
        var path = Path()
        for i in 0..<10 {
            let angle = Double(i) * .pi / 5
            let radius = i % 2 == 0 ? radius : innerRadius
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle)) * radius,
                y: center.y + CGFloat(sin(angle)) * radius
            )
            
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

// 钻石形状
struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let width = rect.width / 2
        let height = rect.height / 2
        
        var path = Path()
        path.move(to: CGPoint(x: center.x, y: center.y - height))
        path.addLine(to: CGPoint(x: center.x + width, y: center.y))
        path.addLine(to: CGPoint(x: center.x, y: center.y + height))
        path.addLine(to: CGPoint(x: center.x - width, y: center.y))
        path.closeSubpath()
        return path
    }
} 