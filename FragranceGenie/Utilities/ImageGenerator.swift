import SwiftUI
import UIKit

/// Utility for generating images from SwiftUI views
@MainActor
class ImageGenerator {
    
    /// Generate a UIImage from a SwiftUI view
    /// - Parameters:
    ///   - view: The SwiftUI view to render
    ///   - size: The size of the image to generate
    /// - Returns: A UIImage representation of the view
    static func generateImage<Content: View>(
        from view: Content,
        size: CGSize
    ) async -> UIImage? {
        let hostingController = UIHostingController(rootView: view)
        hostingController.view.frame = CGRect(origin: .zero, size: size)
        hostingController.view.backgroundColor = .clear
        
        // Force layout
        hostingController.view.setNeedsLayout()
        hostingController.view.layoutIfNeeded()
        
        // Wait a bit for async image loading (if any)
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            hostingController.view.layer.render(in: context.cgContext)
        }
        
        return image
    }
    
    /// Generate a UIImage from a SwiftUI view using ImageRenderer (iOS 16+)
    /// - Parameters:
    ///   - view: The SwiftUI view to render
    ///   - size: The size of the image to generate
    /// - Returns: A UIImage representation of the view
    @available(iOS 16.0, *)
    static func generateImageWithRenderer<Content: View>(
        from view: Content,
        size: CGSize
    ) async -> UIImage? {
        let renderer = ImageRenderer(content: view)
        renderer.proposedSize = .init(size)
        
        // Wait longer for async image loading (fragrance images need time)
        // Try multiple times to ensure images are loaded
        for _ in 0..<3 {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            if let image = renderer.uiImage {
                return image
            }
        }
        
        return renderer.uiImage
    }
}

