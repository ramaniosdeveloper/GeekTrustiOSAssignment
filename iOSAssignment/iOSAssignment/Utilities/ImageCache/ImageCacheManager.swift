//
//  ImageCacheManager.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//  Custom Image Caching with Memory and Disk Cache
//

import UIKit

final class ImageCacheManager {
    static let shared = ImageCacheManager()
    
    private let memoryCache = NSCache<NSString, UIImage>()
    private let diskCacheDirectory: URL
    private let cacheQueue = DispatchQueue(label: "com.iosassignment.imagecache", attributes: .concurrent)
    
    // Thread-safe actor for managing active downloads
    private actor DownloadTracker {
        private var activeDownloads: [String: Task<UIImage?, Never>] = [:]
        
        func getTask(for key: String) -> Task<UIImage?, Never>? {
            return activeDownloads[key]
        }
        
        func setTask(_ task: Task<UIImage?, Never>, for key: String) {
            activeDownloads[key] = task
        }
        
        func removeTask(for key: String) {
            activeDownloads[key] = nil
        }
        
        func cancelTask(for key: String) {
            activeDownloads[key]?.cancel()
            activeDownloads[key] = nil
        }
    }
    
    private let downloadTracker = DownloadTracker()
    
    private init() {
        // Setup memory cache
        memoryCache.countLimit = 100
        memoryCache.totalCostLimit = 50 * 1024 * 1024 // 50 MB
        
        // Setup disk cache directory
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        diskCacheDirectory = cacheDir.appendingPathComponent("ImageCache")
        
        // Create directory if needed
        try? FileManager.default.createDirectory(at: diskCacheDirectory, withIntermediateDirectories: true)
        
        // Listen for memory warnings
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(clearMemoryCache),
            name: UIApplication.didReceiveMemoryWarningNotification,
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Public Methods
    
    func loadImage(from urlString: String) async -> UIImage? {
        let cacheKey = NSString(string: urlString)
        
        // Check memory cache
        if let cachedImage = memoryCache.object(forKey: cacheKey) {
            return cachedImage
        }
        
        // Check if download is already in progress (thread-safe)
        if let existingTask = await downloadTracker.getTask(for: urlString) {
            return await existingTask.value
        }
        
        // Check disk cache
        if let diskImage = loadFromDisk(urlString: urlString) {
            memoryCache.setObject(diskImage, forKey: cacheKey)
            return diskImage
        }
        
        // Download image
        let downloadTask = Task { () -> UIImage? in
            await self.downloadImage(from: urlString)
        }
        
        await downloadTracker.setTask(downloadTask, for: urlString)
        let image = await downloadTask.value
        await downloadTracker.removeTask(for: urlString)
        
        return image
    }
    
    func cancelLoad(for urlString: String) {
        Task {
            await downloadTracker.cancelTask(for: urlString)
        }
    }
    
    @objc func clearMemoryCache() {
        memoryCache.removeAllObjects()
    }
    
    func clearDiskCache() {
        cacheQueue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            try? FileManager.default.removeItem(at: self.diskCacheDirectory)
            try? FileManager.default.createDirectory(at: self.diskCacheDirectory, withIntermediateDirectories: true)
        }
    }
    
    // MARK: - Private Methods
    
    private func downloadImage(from urlString: String) async -> UIImage? {
        guard let url = URL(string: urlString) else { return nil }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let image = UIImage(data: data) else { return nil }
            
            let cacheKey = NSString(string: urlString)
            
            // Save to memory cache
            memoryCache.setObject(image, forKey: cacheKey)
            
            // Save to disk cache
            saveToDisk(data: data, urlString: urlString)
            
            return image
        } catch {
            print("Failed to download image: \(error.localizedDescription)")
            return nil
        }
    }
    
    private func saveToDisk(data: Data, urlString: String) {
        cacheQueue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            let filename = self.cacheFileName(for: urlString)
            let fileURL = self.diskCacheDirectory.appendingPathComponent(filename)
            try? data.write(to: fileURL)
        }
    }
    
    private func loadFromDisk(urlString: String) -> UIImage? {
        let filename = cacheFileName(for: urlString)
        let fileURL = diskCacheDirectory.appendingPathComponent(filename)
        
        guard let data = try? Data(contentsOf: fileURL),
              let image = UIImage(data: data) else {
            return nil
        }
        
        return image
    }
    
    private func cacheFileName(for urlString: String) -> String {
        guard let data = urlString.data(using: .utf8) else {
            return "unknown"
        }
        return data.base64EncodedString()
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

