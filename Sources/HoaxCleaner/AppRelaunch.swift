import AppKit
import HoaxCleanerCore

/// 지금 앱이 끝나기를 기다렸다가 appURL의 앱을 여는 셸을 띄우고 앱을 끝낸다.
/// 셸 문장은 고정이고, PID와 경로는 위치 인자로만 넘긴다.
/// 셸을 띄우지 못해도 앱을 끝낸다. 새 앱은 이미 제자리에 있으므로(업데이트는 교체, 옮기기는 복사 완료) 사용자가 다시 열면 된다.
@MainActor
func relaunch(at appURL: URL) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/sh")
    process.arguments = [
        "-c", #"while /bin/kill -0 "$1" 2>/dev/null; do /bin/sleep 0.2; done; /usr/bin/open "$2""#,
        "sh", String(ProcessInfo.processInfo.processIdentifier), appURL.path,
    ]
    try? process.run()
    // 창에 시트(업데이트 창)가 붙어 있으면 macOS가 종료를 취소하므로 먼저 닫는다.
    for window in NSApp.windows {
        if let sheet = window.attachedSheet { window.endSheet(sheet) }
    }
    NSApp.terminate(nil)
}

/// macOS가 앱을 임시 위치로 옮겨 실행했는지(App Translocation)와 원래 경로.
/// Security 프레임워크의 함수를 찾지 못하거나 확인에 실패하면 경로로 판단하고 원래 경로는 모른다(nil).
func translocation(of bundleURL: URL) -> (isTranslocated: Bool, original: URL?) {
    typealias IsTranslocatedURL = @convention(c) (CFURL, UnsafeMutablePointer<Bool>, UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool
    typealias CreateOriginalPathForURL = @convention(c) (CFURL, UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Unmanaged<CFURL>?

    let fallback = (isTranslocated: bundleURL.path.contains("/AppTranslocation/"), original: URL?.none)
    // 시스템 프레임워크라 내리지 않으므로 dlclose하지 않는다.
    guard let handle = dlopen("/System/Library/Frameworks/Security.framework/Security", RTLD_NOW),
          let isSymbol = dlsym(handle, "SecTranslocateIsTranslocatedURL"),
          let createSymbol = dlsym(handle, "SecTranslocateCreateOriginalPathForURL")
    else { return fallback }
    let isTranslocatedURL = unsafeBitCast(isSymbol, to: IsTranslocatedURL.self)
    let createOriginalPath = unsafeBitCast(createSymbol, to: CreateOriginalPathForURL.self)

    var isTranslocated = false
    guard isTranslocatedURL(bundleURL as CFURL, &isTranslocated, nil) else { return fallback }
    guard isTranslocated else { return (false, nil) }
    let original = createOriginalPath(bundleURL as CFURL, nil)?.takeRetainedValue() as URL?
    return (true, original)
}

/// 읽기 전용 위치(DMG)에서 켜졌을 때 그 볼륨의 마운트 지점. `/Volumes` 아래가 아니거나 원래 경로를 모르면 nil.
func installVolumePath(for location: AppLocation) -> String? {
    guard case .elsewhere(let original?, readOnly: true) = location,
          let volume = try? original.resourceValues(forKeys: [.volumeURLKey]).volume
    else { return nil }
    let path = volume.path
    return path.hasPrefix("/Volumes/") ? path : nil
}
