// Lot C (TC-02). Rend les PNG de l'icône depuis le même dessin que l'icône adaptative (DESIGN § 8).
// Usage : swift icone_application.swift <dossier res/>
// Grille de 108 unités ; on montre les 72 unités centrales (18 → 90), comme le masque d'une icône adaptative.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let res = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
func couleur(_ hex: UInt32) -> CGColor {
  CGColor(colorSpace: cs, components: [CGFloat((hex >> 16) & 0xFF) / 255, CGFloat((hex >> 8) & 0xFF) / 255, CGFloat(hex & 0xFF) / 255, 1])!
}
let panneau = couleur(0x12263A), fleuve = couleur(0x9CC3E0), blanc = couleur(0xFFFFFF)

func rendre(_ taille: Int, arrondi: Bool, vers chemin: String) {
  let s = CGFloat(taille)
  let ctx = CGContext(data: nil, width: taille, height: taille, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  ctx.setShouldAntialias(true)
  ctx.interpolationQuality = .high
  ctx.translateBy(x: 0, y: s); ctx.scaleBy(x: 1, y: -1) // y vers le bas, comme le vecteur Android
  var cadre = CGRect(x: 0, y: 0, width: s, height: s)
  if arrondi {
    // Icône d'Android 7 : carré arrondi, 1 dp de marge sur 48.
    cadre = cadre.insetBy(dx: s / 48, dy: s / 48)
    let r = cadre.width * 0.16
    ctx.addPath(CGPath(roundedRect: cadre, cornerWidth: r, cornerHeight: r, transform: nil))
    ctx.clip()
  }
  ctx.setFillColor(panneau); ctx.fill(cadre)
  let k = cadre.width / 72
  ctx.translateBy(x: cadre.minX - 18 * k, y: cadre.minY - 18 * k)
  ctx.scaleBy(x: k, y: k)
  let f = CGMutablePath()
  f.move(to: CGPoint(x: 8, y: 54))
  f.addCurve(to: CGPoint(x: 44, y: 66), control1: CGPoint(x: 24, y: 55), control2: CGPoint(x: 36, y: 58))
  f.addCurve(to: CGPoint(x: 58, y: 100), control1: CGPoint(x: 52, y: 74), control2: CGPoint(x: 56, y: 86))
  ctx.addPath(f); ctx.setStrokeColor(fleuve); ctx.setLineWidth(11); ctx.setLineCap(.round); ctx.setLineJoin(.round)
  ctx.strokePath()
  let croix: [(CGFloat, CGFloat)] = [(57, 24), (71, 24), (71, 35), (82, 35), (82, 49), (71, 49), (71, 60), (57, 60),
                                    (57, 49), (46, 49), (46, 35), (57, 35)]
  let c = CGMutablePath(); c.addLines(between: croix.map { CGPoint(x: $0.0, y: $0.1) }); c.closeSubpath()
  ctx.addPath(c); ctx.setFillColor(blanc); ctx.fillPath()
  let image = ctx.makeImage()!
  let url = URL(fileURLWithPath: chemin)
  let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(dest, image, nil)
  precondition(CGImageDestinationFinalize(dest), "écriture impossible : \(chemin)")
  print("\(chemin) : \(taille) px")
}

for (dossier, taille) in [("ldpi", 36), ("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)] {
  rendre(taille, arrondi: true, vers: "\(res)/mipmap-\(dossier)/ic_launcher.png")
}
// Play Store et web : carré plein de 512 px, sans transparence (le store applique son propre masque).
rendre(512, arrondi: false, vers: "\(res)/playstore-icon.png")
rendre(512, arrondi: false, vers: "\(res)/ic_launcher-web.png")
