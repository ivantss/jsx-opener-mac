import Foundation
import CoreServices

let bundleID = "com.ivan.jsxopener" as CFString

// 1) Our exported UTI
let uti1 = "com.ivan.jsx-source" as CFString
let s1 = LSSetDefaultRoleHandlerForContentType(uti1, .all, bundleID)
print("com.ivan.jsx-source -> \(s1)")

// 2) The UTI LaunchServices actually maps the .jsx extension to (belt and suspenders)
if let dyn = UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension, "jsx" as CFString, nil)?.takeRetainedValue() {
    print("extension jsx resolves to: \(dyn)")
    let s2 = LSSetDefaultRoleHandlerForContentType(dyn, .all, bundleID)
    print("\(dyn) -> \(s2)")
}
