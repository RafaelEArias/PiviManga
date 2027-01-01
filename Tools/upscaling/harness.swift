// Runs the app's MultiArrayModel.swift on macOS with small stand-ins for app types.
// Usage: harness <model.mlpackage> <input.png> <output.png> <fast|best>
import CoreGraphics
import CoreML
import Foundation
import ImageIO

enum UpscaleQuality { case fast, best }
struct QualityKey { func get() -> UpscaleQuality { CommandLine.arguments[4] == "best" ? .best : .fast } }
struct ReaderStub { let upscaleQuality = QualityKey() }
enum AppSettings { static let reader = ReaderStub() }
struct LoggerStub { func error(_ text: String) { print("ERROR: \(text)"); exit(1) } }
enum LogManager { static let logger = LoggerStub() }

@main
struct Harness {
    static func main() async throws {
        let args = CommandLine.arguments
        let compiled = try await MLModel.compileModel(at: URL(fileURLWithPath: args[1]))
        let model = MultiArrayModel(
            model: try MLModel(contentsOf: compiled),
            config: ["inputName": "input", "outputName": "output", "blockSize": 256, "tileOverlap": 20, "grayscaleOnly": true]
        )
        let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: args[2]) as CFURL, nil)!
        let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
        let start = Date()
        guard let output = await model.process(image) else { fatalError("no output") }
        print("\(args[2]) \(args[4]): \(image.width)x\(image.height) -> \(output.width)x\(output.height) in \(Date().timeIntervalSince(start)) s")
        let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[3]) as CFURL, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, output, nil)
        guard CGImageDestinationFinalize(destination) else { fatalError("could not write output") }
    }
}
