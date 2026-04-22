//
//  HomeView.swift
//  VSR
//
//  Created by YunZhi Net Co.,Ltd on 2025/8/31.
//

import SwiftUI

struct HomeView: View {
    @State private var inputText = ""
    @StateObject private var parseService = VideoParseService()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 顶部图像
                    Image("video") // 需要在Assets.xcassets中添加名为"video"的图像
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 120)
                        .padding(.top, 20)
                    
                    // 公告栏
                    HStack(spacing: 8) {
                        Image(systemName: "megaphone.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 16))
                        
                        Text("每日解析次数：100次，且用且珍惜！")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.orange.opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 20)
                    
                    // 输入框
                    HStack {
                        Image(systemName: "text.bubble.fill")
                            .foregroundColor(.blue)
                            .font(.system(size: 18))
                        
                        TextField("请输入短视频链接...", text: $inputText)
                            .font(.system(size: 16))
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        
                        if !inputText.isEmpty {
                            Button(action: {
                                inputText = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                                    .font(.system(size: 16))
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 20)
                    .frame(height: 50)
                    
                    // 粘贴按钮
                    Button(action: {
                        if let string = UIPasteboard.general.string {
                            inputText = string
                        }
                    }) {
                        HStack {
                            Image(systemName: "doc.on.clipboard")
                                .foregroundColor(.white)
                                .font(.system(size: 16))
                            
                            Text("粘贴")
                                .foregroundColor(.white)
                                .font(.system(size: 16, weight: .medium))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.black)
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // 提交按钮
                    Button(action: {
                        Task {
                            await parseService.parseVideo(url: inputText)
                        }
                    }) {
                        HStack {
                            if parseService.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "paperplane.fill")
                                    .foregroundColor(.white)
                                    .font(.system(size: 16))
                            }
                            
                            Text(parseService.isLoading ? "解析中..." : "开始解析")
                                .foregroundColor(.white)
                                .font(.system(size: 16, weight: .medium))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(parseService.isLoading ? Color.gray : Color.black)
                        )
                    }
                    .disabled(inputText.isEmpty || parseService.isLoading)
                    .padding(.horizontal, 20)
                    
                    // 错误信息显示
                    if let errorMessage = parseService.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.system(size: 14))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                    }
                    
                    // 解析结果显示
                    if let result = parseService.parseResult {
                        VideoResultView(result: result)
                    }
                    
                    Spacer(minLength: 20)
                }
            }
            .navigationTitle("短视频去水印")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    HomeView()
} 