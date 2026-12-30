import SwiftUI

/// اعداد نقطه‌ای LED — امضای نمونه‌ی طراحی.
/// به‌جای باندل فونت، ارقام به‌صورت رویه‌ای با Canvas کشیده می‌شوند:
/// بدون ریسک لایسنس/ثبت فونت و در هر اندازه تیز.
struct DottedText: View {
    let text: String
    var height: CGFloat = 44
    var color: Color = .white

    // الگوی ۵×۷ برای ارقام و نشانه‌ها؛ هر رشته یک ردیف است.
    private static let glyphs: [Character: [String]] = [
        "0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
        "1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
        "2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
        "3": ["#####", "...#.", "..#..", "...#.", "....#", "#...#", ".###."],
        "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
        "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
        "6": ["..#..", ".#...", "#....", "####.", "#...#", "#...#", ".###."],
        "7": ["#####", "....#", "...#.", "..#..", "..#..", "..#..", "..#.."],
        "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
        "9": [".###.", "#...#", "#...#", ".####", "....#", "...#.", "..#.."],
        "-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
        "%": ["##..#", "##.#.", "....#", "...#.", "..#..", ".#...", "#..##"],
        "°": [".##..", "#..#.", "#..#.", ".##..", ".....", ".....", "....."],
        ".": [".....", ".....", ".....", ".....", ".....", ".##..", ".##.."],
        " ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
    ]

    private var columns: Int { text.count * 6 - 1 }

    var body: some View {
        Canvas { context, size in
            let cell = size.height / 7
            let radius = cell * 0.32
            var xOffset: CGFloat = 0
            for character in text {
                let glyph = Self.glyphs[character] ?? Self.glyphs[" "]!
                for (row, line) in glyph.enumerated() {
                    for (col, pixel) in line.enumerated() where pixel == "#" {
                        let center = CGPoint(
                            x: xOffset + (CGFloat(col) + 0.5) * cell,
                            y: (CGFloat(row) + 0.5) * cell
                        )
                        let rect = CGRect(x: center.x - radius, y: center.y - radius,
                                          width: radius * 2, height: radius * 2)
                        context.fill(Path(ellipseIn: rect), with: .color(color))
                    }
                }
                xOffset += cell * 6
            }
        }
        .frame(width: height / 7 * CGFloat(columns), height: height)
        .accessibilityLabel(text)
    }
}
