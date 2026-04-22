//
//  VSRApp.swift
//  VSR
//
//  Created by YunZhi Net Co.,Ltd on 2025/8/31.
//

import SwiftUI

@main
struct VSRApp: App {
    // 使用AppStorage跟踪用户是否已经看过引导页
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    
    var body: some Scene {
        WindowGroup {
            // 根据用户是否已经看过引导页来决定显示引导页还是主页
            if !hasSeenOnboarding {
                OnboardingView()
            } else {
                ContentView()
            }
        }
    }
}
