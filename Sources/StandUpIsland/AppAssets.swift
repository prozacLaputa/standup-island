import AppKit
import SwiftUI

enum AppAssets {
    static let mascot = image(named: "Mascot")
    static let appIcon = image(named: "AppIcon")

    private static func image(named name: String) -> NSImage {
        if let image = NSImage(named: name) {
            return image
        }

        guard
            let url = Bundle.main.url(forResource: name, withExtension: "png"),
            let image = NSImage(contentsOf: url)
        else {
            return NSImage(systemSymbolName: "drop.fill", accessibilityDescription: name) ?? NSImage()
        }

        return image
    }
}

struct MascotImage: View {
    var size: CGFloat

    var body: some View {
        Image(nsImage: AppAssets.mascot)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityLabel("起身岛水滴助手小滴")
    }
}
