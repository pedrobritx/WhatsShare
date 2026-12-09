import Foundation
import ImageIO
import UniformTypeIdentifiers

enum PhotoAttachment {
    enum PhotoError: LocalizedError, Equatable {
        case unreadableImage
        case encodingFailed

        var errorDescription: String? {
            switch self {
            case .unreadableImage: "Couldn’t read the photo. Make sure it’s available in Photos and try again."
            case .encodingFailed: "Couldn’t prepare the photo for WhatsApp."
            }
        }
    }

    static func prepare(from provider: NSItemProvider, in directory: URL) async throws -> URL {
        guard let type = provider.registeredContentTypes.first(where: { $0.conforms(to: .image) }) else {
            throw PhotoError.unreadableImage
        }

        let destination = directory.appendingPathComponent(UUID().uuidString + ".jpg")
        do {
            try await writePhoto(from: provider, type: type, to: destination)
            try Task.checkCancellation()
            return destination
        } catch {
            try? FileManager.default.removeItem(at: destination)
            throw error
        }
    }

    private static func writePhoto(from provider: NSItemProvider, type: UTType, to destination: URL) async throws {
        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                _ = provider.loadFileRepresentation(forTypeIdentifier: type.identifier) { file, _ in
                    // The provider can delete its temporary file when this callback returns.
                    continuation.resume(with: Result {
                        guard let file else { throw PhotoError.unreadableImage }
                        try writeJPEG(from: CGImageSourceCreateWithURL(file as CFURL, nil), to: destination)
                    })
                }
            }
            return
        } catch PhotoError.unreadableImage {
            try Task.checkCancellation()
        }

        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                _ = provider.loadDataRepresentation(for: type) { data, _ in
                    continuation.resume(with: Result {
                        guard let data else { throw PhotoError.unreadableImage }
                        try writeJPEG(from: CGImageSourceCreateWithData(data as CFData, nil), to: destination)
                    })
                }
            }
            return
        } catch PhotoError.unreadableImage {
            try Task.checkCancellation()
        }

        // Photos can provide public.file-url as serialized URL data through the legacy item API.
        for itemType in [UTType.fileURL, type] where provider.hasItemConformingToTypeIdentifier(itemType.identifier) {
            do {
                try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                    provider.loadItem(forTypeIdentifier: itemType.identifier, options: nil) { item, _ in
                        continuation.resume(with: Result {
                            let data = try photoData(from: item, type: itemType)
                            try writeJPEG(from: CGImageSourceCreateWithData(data as CFData, nil), to: destination)
                        })
                    }
                }
                return
            } catch PhotoError.unreadableImage {
                try Task.checkCancellation()
            }
        }
        throw PhotoError.unreadableImage
    }

    private static func photoData(from item: NSSecureCoding?, type: UTType) throws -> Data {
        let data = item as? Data
        let fileURL = (item as? URL) ?? (type == .fileURL
            ? data.flatMap { URL(dataRepresentation: $0, relativeTo: nil) } : nil)
        if let fileURL, fileURL.isFileURL {
            let accessing = fileURL.startAccessingSecurityScopedResource()
            defer { if accessing { fileURL.stopAccessingSecurityScopedResource() } }
            if let data = try? Data(contentsOf: fileURL, options: .mappedIfSafe) { return data }
        } else if type != .fileURL, let data {
            return data
        }
        throw PhotoError.unreadableImage
    }

    private static func writeJPEG(from source: CGImageSource?, to destination: URL) throws {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 4096
        ]
        guard let source,
              let identifier = CGImageSourceGetType(source),
              UTType(identifier as String)?.conforms(to: .image) == true,
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
        else {
            throw PhotoError.unreadableImage
        }

        guard let jpeg = CGImageDestinationCreateWithURL(
            destination as CFURL, UTType.jpeg.identifier as CFString, 1, nil
        ) else {
            throw PhotoError.encodingFailed
        }
        let properties = [kCGImageDestinationLossyCompressionQuality: 0.92] as CFDictionary
        CGImageDestinationAddImage(jpeg, image, properties)
        guard CGImageDestinationFinalize(jpeg) else { throw PhotoError.encodingFailed }
    }
}
