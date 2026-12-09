import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers

struct WhatsShareTests {
    @Test func preparesOrientedPhotoFromFileProvider() async throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let input = directory.appendingPathComponent("source.jpg")
        try photoData(type: .jpeg, properties: [kCGImagePropertyOrientation: 6]).write(to: input)

        let provider = NSItemProvider()
        provider.registerFileRepresentation(forTypeIdentifier: UTType.jpeg.identifier,
                                            fileOptions: [], visibility: .all) { completion in
            completion(input, false, nil)
            return nil
        }

        let result = try await PhotoAttachment.prepare(from: provider, in: directory)
        let source = try #require(CGImageSourceCreateWithURL(result as CFURL, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        #expect(result != input)
        #expect(CGImageSourceGetType(source) as String? == UTType.jpeg.identifier)
        #expect(image.width == 2)
        #expect(image.height == 4)
        let original = try Data(contentsOf: input)
        #expect(!original.isEmpty)
    }

    @Test func preparesJPEGFromDataProvider() async throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let provider = dataProvider(try photoData(type: .png))

        let result = try await PhotoAttachment.prepare(from: provider, in: directory)
        let source = try #require(CGImageSourceCreateWithURL(result as CFURL, nil))
        #expect(CGImageSourceGetType(source) as String? == UTType.jpeg.identifier)
    }

    @Test func preparesPhotoFromLegacyURLProvider() async throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let input = directory.appendingPathComponent("source.png")
        try photoData(type: .png).write(to: input)
        let provider = NSItemProvider(item: input as NSURL, typeIdentifier: UTType.image.identifier)

        let result = try await PhotoAttachment.prepare(from: provider, in: directory)
        let source = try #require(CGImageSourceCreateWithURL(result as CFURL, nil))
        #expect(CGImageSourceGetType(source) as String? == UTType.jpeg.identifier)
    }

    @Test func preparesPhotoFromSerializedFileURL() async throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let original = directory.appendingPathComponent("source.jpg")
        try photoData(type: .jpeg).write(to: original)
        let provider = NSItemProvider(
            item: original.dataRepresentation as NSData, typeIdentifier: UTType.fileURL.identifier
        )
        let unavailable = directory.appendingPathComponent("unavailable.jpg")
        provider.registerItem(forTypeIdentifier: UTType.jpeg.identifier) { completion, _, _ in
            completion?(unavailable as NSURL, nil)
        }

        let result = try await PhotoAttachment.prepare(from: provider, in: directory)
        let source = try #require(CGImageSourceCreateWithURL(result as CFURL, nil))
        #expect(CGImageSourceGetType(source) as String? == UTType.jpeg.identifier)
    }

    @Test func rejectsInvalidImageWithoutLeavingAFile() async throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let provider = dataProvider(Data("invalid photo".utf8))

        await #expect(throws: PhotoAttachment.PhotoError.unreadableImage) {
            try await PhotoAttachment.prepare(from: provider, in: directory)
        }
        #expect(try FileManager.default.contentsOfDirectory(atPath: directory.path).isEmpty)
    }

    private func temporaryDirectory() throws -> URL {
        let directory = URL.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        return directory
    }

    private func photoData(type: UTType, properties: [CFString: Any] = [:]) throws -> Data {
        let context = try #require(CGContext(
            data: nil, width: 4, height: 2, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        context.setFillColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        let image = try #require(context.makeImage())
        let output = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(
            output, type.identifier as CFString, 1, nil
        ))
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        try #require(CGImageDestinationFinalize(destination))
        return output as Data
    }

    private func dataProvider(_ data: Data) -> NSItemProvider {
        let provider = NSItemProvider()
        provider.registerDataRepresentation(forTypeIdentifier: UTType.png.identifier, visibility: .all) { completion in
            completion(data, nil)
            return nil
        }
        return provider
    }
}
