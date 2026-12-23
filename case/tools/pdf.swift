import PDFKit
import AppKit
let a = CommandLine.arguments
let d = PDFDocument(url: URL(fileURLWithPath: a[1]))!
for s in a.dropFirst(2) {
  let p = d.page(at: Int(s)! - 1)!
  let r = p.bounds(for: .mediaBox)
  let img = p.thumbnail(of: NSSize(width: r.width*2.5, height: r.height*2.5), for: .mediaBox)
  let png = NSBitmapImageRep(data: img.tiffRepresentation!)!.representation(using: .png, properties: [:])!
  try! png.write(to: URL(fileURLWithPath: "/tmp/p\(s).png"))
}
