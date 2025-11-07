import UIKit


struct ColorWrapper: Codable {
    var red: CGFloat
    var green: CGFloat
    var blue: CGFloat
    var alpha: CGFloat

    init(color: UIColor) {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0

        if color.getRed(&r, green: &g, blue: &b, alpha: &a) {
            self.red = r
            self.green = g
            self.blue = b
            self.alpha = a
        } else {
            // Fallback: attempt to convert to compatible color space or default to white
            let converted = color.cgColor.converted(to: CGColorSpaceCreateDeviceRGB(), intent: .defaultIntent, options: nil)
            if let cg = converted, let components = cg.components, components.count >= 4 {
                self.red = components[0]
                self.green = components[1]
                self.blue = components[2]
                self.alpha = components[3]
            } else {
                self.red = 1
                self.green = 1
                self.blue = 1
                self.alpha = 1
            }
        }
    }

    var uiColor: UIColor {
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}
