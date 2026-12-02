//
//  ShareKidsSaveOcean.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 11/23/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import UIKit
import LinkPresentation

@MainActor
class ShareKidsSaveOcean: NSObject, @preconcurrency UIActivityItemSource {

    private let iconImage = UIImage(imageLiteralResourceName: "iconToShare")
    private let appName = Configuration.appName
    private let appUrl = Configuration.appStoreUrl

    static func share(target: UIViewController, text: String? = nil, origin: CGPoint? = nil, completion: (() -> Void)? = nil) {

        let text = text ?? "shareAppDescription".localized()
        let objectsToShare = [text, ShareKidsSaveOcean()] as [Any]
        let activityVC = UIActivityViewController(activityItems: objectsToShare, applicationActivities: nil)

        if #available(iOS 16.0, *) {
            activityVC.popoverPresentationController?.sourceItem = target.view
        }

        target.present(activityVC, animated: true) {
            completion?()
        }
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

         if let tmpImageUrl = urlForPreviewScaledImage(iconImage) {
             metadata.iconProvider = NSItemProvider(contentsOf: tmpImageUrl)
         }

         return metadata
     }

    private func urlForPreviewScaledImage(_ image: UIImage) -> URL? {

        let tmpUrl = FileManager.default.temporaryDirectory.appendingPathComponent("tmpScaledIcon.png")
        let scaledImage = image.scaleToSize(CGSize(width: 40, height: 40))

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

@MainActor
private extension UIImage {

    func scaleToSize(_ newSize: CGSize) -> UIImage {

        let minimumSize = newSize.width

        let format = UIGraphicsImageRendererFormat.init()
        format.opaque = true
        format.scale = scale

        let imageWidth = size.width
        let imageHeight = size.height
        let deviceScale = UIScreen.main.scale
        let resizeFactor = minimumSize * deviceScale  / (imageWidth * scale)

        let size = resizeFactor > 1.0
            ? CGSize(width: imageWidth * resizeFactor, height: imageHeight * resizeFactor)
            : size

        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let size = context.format.bounds.size
            let backgroundColor: UIColor = UITraitCollection.current.userInterfaceStyle == .dark ? .black : .white
            backgroundColor.setFill()
            context.fill(CGRect(x: 0, y: 0, width: size.width, height: size.height))
            draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
