//
//  PhotoManager.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import SwiftUI

struct PhotoManager {
    
    // Get the Documents directory path
    static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }
    
    // Load an image from Documents folder by filename
    static func loadImage(filename: String?) -> UIImage? {
        guard let filename = filename else { return nil }
        let url = documentsDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }
    
    // Save an image to Documents folder, returns the filename
    static func saveImage(_ image: UIImage) -> String? {
        let filename = UUID().uuidString + ".jpg"
        let url = documentsDirectory.appendingPathComponent(filename)
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        do {
            try data.write(to: url)
            return filename
        } catch {
            print("❌ Failed to save image: \(error)")
            return nil
        }
    }
    
    // Delete an image from Documents folder
    static func deleteImage(filename: String?) {
        guard let filename = filename else { return }
        let url = documentsDirectory.appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }
}
