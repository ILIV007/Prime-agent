// Usage: swift cutout.swift <photo> <out.png>
// Lifts the subject out of a photo with Apple's Vision framework (macOS 14+).
// The output keeps the photo's full size, transparent around the subject.
import AppKit
import CoreImage
import Vision

let args = CommandLine.arguments
guard args.count == 3, let image = CIImage(contentsOf: URL(fileURLWithPath: args[1])) else {
  print("usage: swift cutout.swift <photo> <out.png>"); exit(1)
}
let handler = VNImageRequestHandler(ciImage: image)
let request = VNGenerateForegroundInstanceMaskRequest()
try handler.perform([request])
guard let result = request.results?.first else { print("no subject found"); exit(1) }
let masked = try result.generateMaskedImage(
  ofInstances: result.allInstances, from: handler, croppedToInstancesExtent: false)
try CIContext().writePNGRepresentation(
  of: CIImage(cvPixelBuffer: masked), to: URL(fileURLWithPath: args[2]),
  format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
print(args[2])
