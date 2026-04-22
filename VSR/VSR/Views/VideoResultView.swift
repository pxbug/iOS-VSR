import SwiftUI
import Photos
import AVKit

struct VideoResultView: View {
    let result: VideoParseResult
    
    var body: some View {
        VStack(spacing: 20) {
            // 分类标签区域（包含标题）
            CategorySection(result: result)
            
            Spacer(minLength: 20)
        }
        .navigationTitle("解析结果")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 分类标签区域
struct CategorySection: View {
    let result: VideoParseResult
    @State private var selectedTab = "cover"
    @State private var selectedImageIndex = 0
    @State private var showCopyAlert = false
    
    var body: some View {
        VStack(spacing: 16) {
            // 视频标题
            if let title = result.title, !title.isEmpty {
                HStack(spacing: 12) {
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                    
                    Button(action: {
                        copyTitle(title)
                    }) {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .padding(8)
                            .background(
                                Circle()
                                    .fill(Color.black)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            
            // 标签选择器
            HStack(spacing: 0) {
                CategoryTab(title: "封面", id: "cover", isSelected: selectedTab == "cover") {
                    selectedTab = "cover"
                }
                
                CategoryTab(title: "视频", id: "video", isSelected: selectedTab == "video") {
                    selectedTab = "video"
                }
                
                CategoryTab(title: "图片", id: "images", isSelected: selectedTab == "images") {
                    selectedTab = "images"
                }
            }
            .background(Color.gray.opacity(0.2))
            .cornerRadius(12)
            .padding(.horizontal, 20)
            
            // 内容显示区域
            TabView(selection: $selectedTab) {
                // 封面标签页
                CoverTab(result: result)
                    .tag("cover")
                
                // 视频标签页
                VideoTab(result: result)
                    .tag("video")
                
                // 图片标签页
                ImagesTab(result: result, selectedImageIndex: $selectedImageIndex)
                    .tag("images")
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .frame(height: 300)
            
            // 下载区域 - 根据选中的标签页显示对应的下载按钮
            DownloadSection(result: result, selectedTab: selectedTab, selectedImageIndex: selectedImageIndex)
        }
        .alert("复制成功", isPresented: $showCopyAlert) {
            Button("确定") { }
        } message: {
            Text("标题已复制到剪贴板")
        }
    }
    
    // MARK: - 复制标题功能
    private func copyTitle(_ title: String) {
        UIPasteboard.general.string = title
        showCopyAlert = true
    }
}

// MARK: - 分类标签按钮
struct CategoryTab: View {
    let title: String
    let id: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color.black : Color.clear)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - 封面标签页
struct CoverTab: View {
    let result: VideoParseResult
    @State private var showFullScreen = false
    
    var body: some View {
        VStack {
            if let coverURL = result.cover, let url = URL(string: coverURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .cornerRadius(12)
                        .onTapGesture {
                            showFullScreen = true
                        }
                } placeholder: {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle())
                        )
                }
                .frame(height: 250)
                .padding(.horizontal, 20)
                
                Text("点击封面查看大图")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                Text("暂无封面")
                    .foregroundColor(.secondary)
                    .frame(height: 250)
            }
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            if let coverURL = result.cover, let url = URL(string: coverURL) {
                FullScreenImageView(imageURL: url)
            }
        }
    }
}

// MARK: - 视频标签页
struct VideoTab: View {
    let result: VideoParseResult
    @State private var showFullScreen = false
    
    var body: some View {
        VStack {
            if let videoURL = result.url, let url = URL(string: videoURL) {
                VideoThumbnailView(videoURL: url)
                    .frame(height: 250)
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    .onTapGesture {
                        showFullScreen = true
                    }
                
                Text("点击视频预览播放")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                Text("暂无视频")
                    .foregroundColor(.secondary)
                    .frame(height: 250)
            }
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            if let videoURL = result.url, let url = URL(string: videoURL) {
                FullScreenVideoView(videoURL: url)
            }
        }
    }
}

// MARK: - 图片标签页
struct ImagesTab: View {
    let result: VideoParseResult
    @Binding var selectedImageIndex: Int
    
    var body: some View {
        VStack {
            if let images = result.images, !images.isEmpty {
                TabView(selection: $selectedImageIndex) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, imageURL in
                        if let url = URL(string: imageURL) {
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .cornerRadius(12)
                            } placeholder: {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.3))
                                    .overlay(
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle())
                                    )
                            }
                            .tag(index)
                        }
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                .frame(height: 250)
                .padding(.horizontal, 20)
                
                Text("\(selectedImageIndex + 1) / \(images.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                Text("暂无图片")
                    .foregroundColor(.secondary)
                    .frame(height: 250)
            }
        }
    }
}

// MARK: - 下载区域
struct DownloadSection: View {
    let result: VideoParseResult
    let selectedTab: String
    let selectedImageIndex: Int
    
    var body: some View {
        VStack(spacing: 16) {
            Text("下载选项")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                switch selectedTab {
                case "cover":
                    // 封面下载按钮
                    if let coverURL = result.cover, let url = URL(string: coverURL) {
                        DownloadButton(
                            title: "下载封面",
                            icon: "photo.fill",
                            url: url,
                            fileName: "cover.jpg",
                            fileType: .image
                        )
                    } else {
                        Text("暂无封面可下载")
                            .foregroundColor(.secondary)
                            .frame(height: 44)
                    }
                    
                case "video":
                    // 视频下载按钮
                    if let videoURL = result.url, let url = URL(string: videoURL) {
                        DownloadButton(
                            title: "下载视频",
                            icon: "video.fill",
                            url: url,
                            fileName: "video.mp4",
                            fileType: .video
                        )
                    }
                    
                    if let downURL = result.down, let url = URL(string: downURL) {
                        DownloadButton(
                            title: "下载视频(备用)",
                            icon: "video.fill",
                            url: url,
                            fileName: "video_backup.mp4",
                            fileType: .video
                        )
                    }
                    
                    if result.url == nil && result.down == nil {
                        Text("暂无视频可下载")
                            .foregroundColor(.secondary)
                            .frame(height: 44)
                    }
                    
                case "images":
                    // 图片下载按钮
                    if let images = result.images, !images.isEmpty {
                        // 当前显示的图片下载按钮
                        if selectedImageIndex < images.count,
                           let url = URL(string: images[selectedImageIndex]) {
                            DownloadButton(
                                title: "下载当前图片 (\(selectedImageIndex + 1)/\(images.count))",
                                icon: "photo.fill",
                                url: url,
                                fileName: "image_\(selectedImageIndex + 1).jpg",
                                fileType: .image
                            )
                        }
                        
                        // 下载全部图片按钮
                        if images.count > 1 {
                            DownloadAllImagesButton(images: images)
                        }
                    } else {
                        Text("暂无图片可下载")
                            .foregroundColor(.secondary)
                            .frame(height: 44)
                    }
                    
                default:
                    EmptyView()
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - 下载按钮
struct DownloadButton: View {
    let title: String
    let icon: String
    let url: URL
    let fileName: String
    let fileType: FileType
    
    @State private var isDownloading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    enum FileType {
        case video, image
    }
    
    var body: some View {
        Button(action: {
            downloadFile()
        }) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.white)
                    .font(.system(size: 16))
                
                Text(title)
                    .foregroundColor(.white)
                    .font(.system(size: 16, weight: .medium))
                
                if isDownloading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isDownloading ? Color.gray : Color.black)
            )
        }
        .disabled(isDownloading)
        .alert("下载状态", isPresented: $showAlert) {
            Button("确定") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func downloadFile() {
        isDownloading = true
        
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                
                await MainActor.run {
                    if fileType == .video {
                        saveVideoToPhotos(data: data)
                    } else {
                        saveImageToPhotos(data: data)
                    }
                    isDownloading = false
                }
            } catch {
                await MainActor.run {
                    alertMessage = "下载失败: \(error.localizedDescription)"
                    showAlert = true
                    isDownloading = false
                }
            }
        }
    }
    
    private func saveVideoToPhotos(data: Data) {
        // 保存视频到相册
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        do {
            try data.write(to: tempURL)
            
            PHPhotoLibrary.requestAuthorization { status in
                if status == .authorized {
                    PHPhotoLibrary.shared().performChanges({
                        PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: tempURL)
                    }) { success, error in
                        DispatchQueue.main.async {
                            if success {
                                self.alertMessage = "视频已保存到相册"
                            } else {
                                self.alertMessage = "保存失败: \(error?.localizedDescription ?? "未知错误")"
                            }
                            self.showAlert = true
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        self.alertMessage = "需要相册权限才能保存视频"
                        self.showAlert = true
                    }
                }
            }
        } catch {
            alertMessage = "保存失败: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    private func saveImageToPhotos(data: Data) {
        guard let image = UIImage(data: data) else {
            alertMessage = "图片数据无效"
            showAlert = true
            return
        }
        
        PHPhotoLibrary.requestAuthorization { status in
            if status == .authorized {
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAsset(from: image)
                }) { success, error in
                    DispatchQueue.main.async {
                        if success {
                            self.alertMessage = "图片已保存到相册"
                        } else {
                            self.alertMessage = "保存失败: \(error?.localizedDescription ?? "未知错误")"
                        }
                        self.showAlert = true
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.alertMessage = "需要相册权限才能保存图片"
                    self.showAlert = true
                }
            }
        }
    }
}

// MARK: - 下载全部图片按钮
struct DownloadAllImagesButton: View {
    let images: [String]
    
    @State private var isDownloading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var downloadProgress = 0
    
    var body: some View {
        Button(action: {
            downloadAllImages()
        }) {
            HStack {
                Image(systemName: "photo.stack.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 16))
                
                if isDownloading {
                    Text("下载中... (\(downloadProgress)/\(images.count))")
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .medium))
                    
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Text("下载全部图片 (\(images.count)张)")
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .medium))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isDownloading ? Color.gray : Color.black)
            )
        }
        .disabled(isDownloading)
        .alert("下载状态", isPresented: $showAlert) {
            Button("确定") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func downloadAllImages() {
        isDownloading = true
        downloadProgress = 0
        
        Task {
            var successCount = 0
            var failCount = 0
            
            for (index, imageURLString) in images.enumerated() {
                guard let url = URL(string: imageURLString) else {
                    failCount += 1
                    await MainActor.run {
                        downloadProgress = index + 1
                    }
                    continue
                }
                
                do {
                    let (data, _) = try await URLSession.shared.data(from: url)
                    
                    await MainActor.run {
                        saveImageToPhotos(data: data, index: index + 1) { success in
                            if success {
                                successCount += 1
                            } else {
                                failCount += 1
                            }
                        }
                        downloadProgress = index + 1
                    }
                } catch {
                    failCount += 1
                    await MainActor.run {
                        downloadProgress = index + 1
                    }
                }
                
                // 添加小延迟避免过快请求
                try? await Task.sleep(nanoseconds: 200_000_000) // 0.2秒
            }
            
            await MainActor.run {
                isDownloading = false
                if failCount == 0 {
                    alertMessage = "成功下载全部 \(images.count) 张图片到相册"
                } else {
                    alertMessage = "下载完成：成功 \(successCount) 张，失败 \(failCount) 张"
                }
                showAlert = true
            }
        }
    }
    
    private func saveImageToPhotos(data: Data, index: Int, completion: @escaping (Bool) -> Void) {
        guard let image = UIImage(data: data) else {
            completion(false)
            return
        }
        
        PHPhotoLibrary.requestAuthorization { status in
            if status == .authorized {
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAsset(from: image)
                }) { success, error in
                    DispatchQueue.main.async {
                        completion(success)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }
}

// MARK: - 视频缩略图视图
struct VideoThumbnailView: View {
    let videoURL: URL
    
    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .cornerRadius(12)
            
            VStack(spacing: 16) {
                // 播放按钮图标
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "play.fill")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.blue)
                        .offset(x: 2, y: 0)
                }
                
                // 播放提示文字
                VStack(spacing: 8) {
                    Text("点击播放视频")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    
                    Text("支持全屏播放")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .frame(height: 250)
        .padding(.horizontal, 20)
    }
}

// MARK: - 全屏图片视图
struct FullScreenImageView: View {
    let imageURL: URL
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            AsyncImage(url: imageURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .navigationTitle("封面预览")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("关闭") {
                                dismiss()
                            }
                        }
                    }
            } placeholder: {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            }
        }
    }
}

// MARK: - 全屏视频视图
struct FullScreenVideoView: View {
    let videoURL: URL
    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?
    
    var body: some View {
        NavigationView {
            ZStack {
                if let player = player {
                    VideoPlayer(player: player)
                        .onAppear {
                            player.play()
                        }
                        .onDisappear {
                            player.pause()
                        }
                } else {
                    VStack(spacing: 20) {
                        ProgressView("准备播放器...")
                            .progressViewStyle(CircularProgressViewStyle())
                            .scaleEffect(1.5)
                        
                        Text("正在初始化视频播放器")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("视频预览")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") {
                        player?.pause()
                        dismiss()
                    }
                }
            }
            .onAppear {
                setupPlayer()
            }
        }
    }
    
    private func setupPlayer() {
        // 创建播放器
        let newPlayer = AVPlayer(url: videoURL)
        
        // 设置播放器
        newPlayer.automaticallyWaitsToMinimizeStalling = false
        
        // 监听播放器状态
        let playerItem = newPlayer.currentItem
        let observer = playerItem?.observe(\.status, options: [.new, .initial]) { item, _ in
            DispatchQueue.main.async {
                if item.status == .readyToPlay {
                    self.player = newPlayer
                }
            }
        }
        
        // 如果5秒后还没有准备好，也显示播放器
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            if self.player == nil {
                self.player = newPlayer
            }
        }
    }
}

// MARK: - 真正的视频播放器
struct VideoPlayer: UIViewControllerRepresentable {
    let player: AVPlayer
    
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.showsPlaybackControls = true
        controller.allowsPictureInPicturePlayback = true
        return controller
    }
    
    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        uiViewController.player = player
    }
} 