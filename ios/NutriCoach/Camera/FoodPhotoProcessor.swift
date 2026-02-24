import UIKit

final class FoodPhotoProcessor {
    /// Resize and compress image for upload
    static func processForUpload(_ image: UIImage, maxDimension: CGFloat = 1024) -> Data? {
        let size = image.size
        let scale: CGFloat

        if size.width > size.height {
            scale = maxDimension / size.width
        } else {
            scale = maxDimension / size.height
        }

        // Only downscale, never upscale
        let newSize: CGSize
        if scale < 1 {
            newSize = CGSize(width: size.width * scale, height: size.height * scale)
        } else {
            newSize = size
        }

        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }

        // Compress to JPEG at 80% quality
        return resized.jpegData(compressionQuality: 0.8)
    }
}
