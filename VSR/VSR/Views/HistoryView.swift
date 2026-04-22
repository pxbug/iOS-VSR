import SwiftUI

struct HistoryView: View {
    @StateObject private var historyService = HistoryService()
    @State private var searchText = ""
    @State private var showingClearAlert = false
    @State private var selectedRecord: HistoryRecord?
    
    private var filteredRecords: [HistoryRecord] {
        historyService.searchHistory(keyword: searchText)
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if filteredRecords.isEmpty {
                    EmptyHistoryView(hasSearchText: !searchText.isEmpty)
                } else {
                    List {
                        ForEach(filteredRecords) { record in
                            HistoryRowView(record: record) {
                                selectedRecord = record
                            }
                        }
                        .onDelete(perform: deleteRecords)
                    }
                    .listStyle(InsetGroupedListStyle())
                }
            }
            .navigationTitle("解析历史")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "搜索标题或链接")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            showingClearAlert = true
                        }) {
                            Label("清空历史", systemImage: "trash")
                        }
                        .disabled(historyService.historyRecords.isEmpty)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .alert("清空历史记录", isPresented: $showingClearAlert) {
                Button("取消", role: .cancel) { }
                Button("清空", role: .destructive) {
                    historyService.clearAllHistory()
                }
            } message: {
                Text("确定要清空所有历史记录吗？此操作无法撤销。")
            }
            .sheet(item: $selectedRecord) { record in
                NavigationView {
                    VideoResultView(result: record.parseResult)
                        .navigationTitle("历史记录")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button("关闭") {
                                    selectedRecord = nil
                                }
                            }
                        }
                }
            }
        }
    }
    
    private func deleteRecords(at offsets: IndexSet) {
        let recordsToDelete = offsets.map { filteredRecords[$0] }
        for record in recordsToDelete {
            historyService.deleteRecord(record)
        }
    }
}

// MARK: - 历史记录行视图
struct HistoryRowView: View {
    let record: HistoryRecord
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // 缩略图或封面
                AsyncImage(url: URL(string: record.parseResult.cover ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "video.fill")
                                .foregroundColor(.gray)
                                .font(.system(size: 16))
                        )
                }
                .frame(width: 60, height: 60)
                .cornerRadius(8)
                .clipped()
                
                VStack(alignment: .leading, spacing: 4) {
                    // 标题
                    Text(record.displayTitle)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    // URL
                    Text(record.shortURL)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    // 解析时间
                    Text(record.formattedDate)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 箭头指示器
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.system(size: 14))
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - 空历史视图
struct EmptyHistoryView: View {
    let hasSearchText: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: hasSearchText ? "magnifyingglass" : "clock.arrow.circlepath")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text(hasSearchText ? "没有找到相关记录" : "暂无解析历史")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(hasSearchText ? "尝试使用其他关键词搜索" : "解析视频后会在这里显示历史记录")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    HistoryView()
} 