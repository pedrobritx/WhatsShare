"""Check a local Release app before packaging. This does not certify notarization."""
import pathlib
import plistlib
import subprocess
import sys


def run(*arguments):
    return subprocess.run(arguments, check=True, capture_output=True).stdout


app = pathlib.Path(sys.argv[1]).resolve(strict=True)
extension = app / "Contents/PlugIns/WhatsShareExtension.appex"
allowed_entitlements = {
    "com.apple.security.app-sandbox",
    "com.apple.security.files.user-selected.read-only",
    "com.apple.application-identifier",
    "com.apple.developer.team-identifier",
}
bundles = [
    (app, "studio.britx.WhatsShare", "WhatsShare"),
    (extension, "studio.britx.WhatsShare.WhatsShareExtension", "WhatsApp"),
]
for bundle, identifier, display_name in bundles:
    info = plistlib.loads((bundle / "Contents/Info.plist").read_bytes())
    if info["CFBundleIdentifier"] != identifier or info["CFBundleDisplayName"] != display_name:
        raise SystemExit("Unexpected bundle identity")
    if info["LSMinimumSystemVersion"] != "15.0":
        raise SystemExit("Unexpected minimum macOS version")
    run("/usr/bin/codesign", "--verify", "--deep", "--strict", str(bundle))
    entitlements = plistlib.loads(run("/usr/bin/codesign", "-d", "--entitlements", "-", "--xml", str(bundle)))
    if set(entitlements) - allowed_entitlements:
        raise SystemExit("Unexpected entitlements; review before packaging")
    if entitlements.get("com.apple.security.app-sandbox") is not True:
        raise SystemExit("App Sandbox is required")
    signature = subprocess.run(
        ["/usr/bin/codesign", "-d", "--verbose=4", str(bundle)],
        check=True, capture_output=True,
    ).stderr
    if b"runtime" not in signature:
        raise SystemExit("Hardened Runtime is required")
    executable = bundle / "Contents/MacOS" / info["CFBundleExecutable"]
    architectures = set(run("/usr/bin/lipo", "-archs", str(executable)).decode().split())
    if not {"arm64", "x86_64"}.issubset(architectures):
        raise SystemExit("Universal arm64/x86_64 build is required")
    print(f"{bundle.name}: identity, signature, sandbox, hardened runtime and architectures verified")

extension_info = plistlib.loads((extension / "Contents/Info.plist").read_bytes())
rule = extension_info["NSExtension"]["NSExtensionAttributes"]["NSExtensionActivationRule"]
if rule != {"NSExtensionActivationSupportsImageWithMaxCount": 1}:
    raise SystemExit("Unexpected extension activation rule")
for bundle, _, _ in bundles:
    info = plistlib.loads((bundle / "Contents/Info.plist").read_bytes())
    icon = info.get("CFBundleIconFile", "")
    if not icon:
        raise SystemExit("Missing bundle icon")
    icon_path = bundle / "Contents/Resources" / icon
    if not icon_path.exists() and not icon_path.with_suffix(".icns").exists():
        raise SystemExit("Missing icon resource")
print("Single-image activation and both icon resources verified. Notarization is not established.")
