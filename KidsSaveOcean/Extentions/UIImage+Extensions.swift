//
//  UIImage+Extensions.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 6/20/18.
//  Copyright © 2018 KidsSaveOcean. All rights reserved.
//

import Foundation
import UIKit

extension UIImage {

    public convenience init?(color: UIColor, size: CGSize = CGSize(width: 1, height: 1)) {
        let rect = CGRect(origin: .zero, size: size)
        UIGraphicsBeginImageContextWithOptions(rect.size, false, 0.0)
        color.setFill()
        UIRectFill(rect)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        guard let cgImage = image?.cgImage else { return nil }
        self.init(cgImage: cgImage)
    }

    var inverted: UIImage {

        let ciImage = CIImage(image: self)
        var iImage = self
        if let filter = CIFilter(name: "CIColorInvert") {
            filter.setValue(ciImage, forKey: kCIInputImageKey)
            iImage = UIImage(ciImage: filter.outputImage!)
        }
        return iImage
    }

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
