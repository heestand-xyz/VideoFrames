import XCTest
@testable import VideoFrames
#if os(macOS)
import AppKit

final class VideoFramesTests: XCTestCase {

    func testConvertVideoToFrames() async throws {
        let frameCount = 100
        let size = CGSize(width: 16, height: 16)
        let context = try XCTUnwrap(CGContext(
            data: nil,
            width: Int(size.width),
            height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: Int(size.width) * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(CGColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1.0))
        context.fill(CGRect(origin: .zero, size: size))
        let image = NSImage(cgImage: try XCTUnwrap(context.makeImage()), size: size)
        let videoURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("VideoFramesTests-\(UUID().uuidString).mov")
        defer {
            do {
                try FileManager.default.removeItem(at: videoURL)
            } catch {
                XCTFail("Could not remove video fixture: \(error)")
            }
        }

        try await convertFramesToVideo(
            images: Array(repeating: image, count: frameCount),
            fps: 25,
            url: videoURL
        )
        let frames: [NSImage] = try await convertVideoToFrames(from: videoURL)

        XCTAssertEqual(frames.count, frameCount)
        XCTAssertTrue(frames.allSatisfy { $0.size == size })
    }
}
#endif
