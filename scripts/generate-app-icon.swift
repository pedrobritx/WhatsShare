import Foundation

// Regenerate application and extension icons from the approved Figma master PNGs.
// Run from repository root: swift scripts/generate-app-icon.swift
// Prefer fresh per-size Figma exports when the design itself changes.
let fm = FileManager.default
let root = URL(fileURLWithPath: fm.currentDirectoryPath, isDirectory: true)
let design = root.appendingPathComponent("design/icons")
let appMaster = design.appendingPathComponent("WhatsShare.png")
let extensionMaster = design.appendingPathComponent("WhatsApp-extension.png")
let catalog = root.appendingPathComponent("WhatsShare/WhatsShare/Assets.xcassets/AppIcon.appiconset")
let extensionIcon = root.appendingPathComponent("WhatsShare/WhatsShareExtension/icon.icns")
let temp = fm.temporaryDirectory.appendingPathComponent("WhatsShare-icons-" + UUID().uuidString)
let appTemp = temp.appendingPathComponent("app")
let iconset = temp.appendingPathComponent("extension.iconset")
let extensionTemp = temp.appendingPathComponent("extension.icns")

func run(_ executable: String, _ arguments: [String]) throws {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: executable)
    process.arguments = arguments
    try process.run()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else {
        throw NSError(domain: "WhatsShareIconExport", code: Int(process.terminationStatus),
                      userInfo: [NSLocalizedDescriptionKey: "\(executable) failed"])
    }
}

func resize(_ master: URL, to pixels: Int, output: URL) throws {
    if pixels == 1024 {
        try fm.copyItem(at: master, to: output)
    } else {
        try run("/usr/bin/sips", ["-z", String(pixels), String(pixels), master.path, "--out", output.path])
    }
}

guard fm.fileExists(atPath: appMaster.path),
      fm.fileExists(atPath: extensionMaster.path),
      fm.fileExists(atPath: catalog.appendingPathComponent("Contents.json").path) else {
    fatalError("Run from the repository root with the approved Figma PNG masters and asset catalog present.")
}

try fm.createDirectory(at: appTemp, withIntermediateDirectories: true)
defer { try? fm.removeItem(at: temp) }
try fm.createDirectory(at: iconset, withIntermediateDirectories: true)

for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = size * scale
        let appName = "icon-\(size)@\(scale)x.png"
        let suffix = scale == 2 ? "@2x" : ""
        let extensionName = "icon_\(size)x\(size)\(suffix).png"
        try resize(appMaster, to: pixels, output: appTemp.appendingPathComponent(appName))
        try resize(extensionMaster, to: pixels, output: iconset.appendingPathComponent(extensionName))
    }
}

try run("/usr/bin/iconutil", ["-c", "icns", iconset.path, "-o", extensionTemp.path])

// Replace checked-in assets only after all conversions succeed.
for file in try fm.contentsOfDirectory(at: appTemp, includingPropertiesForKeys: nil) {
    try Data(contentsOf: file).write(to: catalog.appendingPathComponent(file.lastPathComponent), options: .atomic)
}
try Data(contentsOf: extensionTemp).write(to: extensionIcon, options: .atomic)
print("Updated both icon asset sets from the approved Figma PNG masters. Build and verify in Xcode.")
