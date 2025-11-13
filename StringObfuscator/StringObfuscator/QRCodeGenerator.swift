//
//  QRCodeGenerator.swift
//  StringObfuscator
//

import SwiftUI
import CoreImage.CIFilterBuiltins

class QRCodeGenerator {
    static let shared = QRCodeGenerator()
    
    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()
    
    private init() {}
    
    func generateQRCode(from string: String, size: CGFloat = 200) -> UIImage? {
        filter.message = Data(string.utf8)
        filter.correctionLevel = "H"
        
        guard let outputImage = filter.outputImage else { return nil }
        
        let transform = CGAffineTransform(scaleX: size / outputImage.extent.width,
                                         y: size / outputImage.extent.height)
        let scaledImage = outputImage.transformed(by: transform)
        
        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    func generateStyledQRCode(from string: String,
                             size: CGFloat = 200,
                             foregroundColor: UIColor = .black,
                             backgroundColor: UIColor = .white) -> UIImage? {
        guard let qrImage = generateQRCode(from: string, size: size) else { return nil }
        
        let renderer = UIGraphicsImageRenderer(size: qrImage.size)
        return renderer.image { context in
            backgroundColor.setFill()
            context.fill(CGRect(origin: .zero, size: qrImage.size))
            
            qrImage.draw(in: CGRect(origin: .zero, size: qrImage.size),
                        blendMode: .normal,
                        alpha: 1.0)
        }
    }
}
