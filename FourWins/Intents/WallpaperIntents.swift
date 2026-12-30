import AppIntents
import SwiftUI
import UIKit
import UniformTypeIdentifiers

@MainActor
enum WallpaperRenderer {
    static let logicalSize = CGSize(width: 393, height: 852)

    static func renderUIImage(state: AppState, customBackdrop: UIImage?) -> UIImage? {
        let view = WallpaperCanvasView(
            state: state,
            customBackdrop: customBackdrop,
            isExport: true
        )
        .frame(width: logicalSize.width, height: logicalSize.height)
        .clipped()

        let renderer = ImageRenderer(content: view)
        renderer.scale = 3.0 // 393x852 @3x = 1179x2556 PNG
        renderer.proposedSize = ProposedViewSize(logicalSize)
        return renderer.uiImage
    }

    static func renderPNGData(state: AppState, customBackdrop: UIImage?) -> Data? {
        renderUIImage(state: state, customBackdrop: customBackdrop)?.pngData()
    }
}

struct GetLockScreenWallpaperIntent: AppIntent {
    static var title: LocalizedStringResource = "Get 4Wins Lock Screen Wallpaper"
    static var description = IntentDescription("Renders your latest 4Wins dashboard wallpaper PNG for Apple Shortcuts Set Wallpaper Photo.")
    static var openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<IntentFile> {
        let snapshot = WinsStore.loadSnapshot()
        guard let pngData = WallpaperRenderer.renderPNGData(
            state: snapshot.state,
            customBackdrop: snapshot.backdrop
        ) else {
            throw NSError(
                domain: "FourWinsWallpaperError",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Could not render wallpaper PNG."]
            )
        }

        let file = IntentFile(
            data: pngData,
            filename: "4wins-lockscreen-\(DateKey.todayString()).png",
            type: .png
        )
        return .result(value: file)
    }
}

struct FourWinsShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GetLockScreenWallpaperIntent(),
            phrases: [
                "Update \(.applicationName) wallpaper",
                "Get \(.applicationName) lock screen"
            ],
            shortTitle: "Get 4Wins Wallpaper",
            systemImageName: "sparkles.rectangle.stack"
        )
    }
}

final class PhotoSaver: NSObject {
    private var completion: ((Result<Void, Error>) -> Void)?

    func save(image: UIImage, completion: @escaping (Result<Void, Error>) -> Void) {
        self.completion = completion
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(handleSave(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    @objc private func handleSave(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer?) {
        if let error = error {
            completion?(.failure(error))
        } else {
            completion?(.success(()))
        }
        completion = nil
    }
}
