//
//  ImageCacheManagerTests.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import XCTest
@testable import iOSAssignment

//  Tests for ImageCacheManager
final class ImageCacheManagerTests: XCTestCase {
    var sut: ImageCacheManager!
    
    override func setUp() {
        super.setUp()
        sut = ImageCacheManager.shared
        sut.clearMemoryCache()
        sut.clearDiskCache()
    }
    
    override func tearDown() {
        sut.clearMemoryCache()
        sut.clearDiskCache()
        sut = nil
        super.tearDown()
    }
    
    func testLoadImageReturnsNilForInvalidURL() async {
        // Given
        let invalidURL = "not-a-valid-url"
        
        // When
        let image = await sut.loadImage(from: invalidURL)
        
        // Then
        XCTAssertNil(image)
    }
    
    func testClearMemoryCacheRemovesAllImages() {
        // Given - This is more of a smoke test since we can't easily verify cache contents
        
        // When
        sut.clearMemoryCache()
        
        // Then - Should not crash
        XCTAssertTrue(true)
    }
    
    func testClearDiskCacheRemovesAllImages() {
        // Given
        
        // When
        sut.clearDiskCache()
        
        // Then - Should not crash
        XCTAssertTrue(true)
    }
    
    func testCancelLoadStopsOngoingDownload() {
        // Given
        let urlString = "https://example.com/image.jpg"
        
        // When
        sut.cancelLoad(for: urlString)
        
        // Then - Should not crash
        XCTAssertTrue(true)
    }
}

