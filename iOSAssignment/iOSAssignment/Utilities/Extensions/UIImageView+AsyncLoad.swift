//
//  UIImageView+AsyncLoad.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//  Convenient extension for async image loading
//

import UIKit

extension UIImageView {
    private static var taskKey: UInt8 = 0
    
    private var loadingTask: Task<Void, Never>? {
        get {
            return objc_getAssociatedObject(self, &Self.taskKey) as? Task<Void, Never>
        }
        set {
            objc_setAssociatedObject(self, &Self.taskKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
    
    func loadImage(from urlString: String, placeholder: UIImage? = nil) {
        // Cancel previous task
        loadingTask?.cancel()
        
        // Set placeholder
        self.image = placeholder
        
        // Start loading
        loadingTask = Task { @MainActor in
            if let image = await ImageCacheManager.shared.loadImage(from: urlString) {
                if !Task.isCancelled {
                    self.image = image
                }
            }
        }
    }
    
    func cancelImageLoad() {
        loadingTask?.cancel()
        loadingTask = nil
    }
}

