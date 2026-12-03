//
//  ShareKidsSaveOcean.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 11/23/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import UIKit
import LinkPresentation

/// The share sheet's item: the App Store link, the app name as the subject,
/// and a link preview with the app icon. Holds only `Sendable` values, so the
/// share sheet can call it from any thread.
final class ShareKidsSaveOcean: NSObject, UIActivityItemSource, Sendable {

    private let appName = Configuration.appName
    private let appUrl = Configuration.appStoreUrl
    /// The icon for the link preview, drawn for the presenting screen.
    private let iconURL: URL?

    private init(iconURL: URL?) {
        self.iconURL = iconURL
    }

    @MainActor
    static func share(target: UIViewController, text: String? = nil) {

        let text = text ?? "shareAppDescription".localized()
        let item = ShareKidsSaveOcean(iconURL: previewIconURL(for: target.traitCollection))
        let activityVC = UIActivityViewController(activityItems: [text, item], applicationActivities: nil)
        activityVC.popoverPresentationController?.sourceItem = target.view

        target.present(activityVC, animated: true)
    }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        return appUrl as Any
    }

    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        return appUrl
    }

    func activityViewController(_ activityViewController: UIActivityViewController, subjectForActivityType activityType: UIActivity.ActivityType?) -> String {
        return appName
    }

    func activityViewControllerLinkMetadata(_ activityViewController: UIActivityViewController) -> LPLinkMetadata? {

        let metadata = LPLinkMetadata()
        metadata.title = appName
        metadata.originalURL = appUrl
        metadata.url = appUrl

        if let iconURL {
            metadata.iconProvider = NSItemProvider(contentsOf: iconURL)
        }

        return metadata
    }

    /// Writes the app icon, scaled for `traits` (display scale, dark mode),
    /// to a temporary PNG for the link preview.
    @MainActor
    private static func previewIconURL(for traits: UITraitCollection) -> URL? {

        let tmpUrl = FileManager.default.temporaryDirectory.appendingPathComponent("tmpScaledIcon.png")
        let scaledImage = UIImage(imageLiteralResourceName: "iconToShare").scaleToSize(
            CGSize(width: 40, height: 40),
            displayScale: traits.displayScale,
            isDark: traits.userInterfaceStyle == .dark
        )

        guard let data = scaledImage.pngData() else { return nil }

        do {
            try data.write(to: tmpUrl)
            return tmpUrl

        } catch {
            print("Error: \(error.localizedDescription)")
            return nil
        }
    }
}

// MARK: - Icon scaling

private extension UIImage {

    func scaleToSize(_ newSize: CGSize, displayScale: CGFloat, isDark: Bool) -> UIImage {

        let minimumSize = newSize.width

        let format = UIGraphicsImageRendererFormat.init()
        format.opaque = true
        format.scale = scale

        let imageWidth = size.width
        let imageHeight = size.height
        let resizeFactor = minimumSize * displayScale / (imageWidth * scale)

        let size = resizeFactor > 1.0
            ? CGSize(width: imageWidth * resizeFactor, height: imageHeight * resizeFactor)
            : size

        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let size = context.format.bounds.size
            let backgroundColor: UIColor = isDark ? .black : .white
            backgroundColor.setFill()
            context.fill(CGRect(x: 0, y: 0, width: size.width, height: size.height))
            draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
