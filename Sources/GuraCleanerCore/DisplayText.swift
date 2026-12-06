import Foundation

extension FoundItem {
    /// 화면에 보여 줄 한 줄 설명.
    public func displayText(home: String, timeZone: TimeZone = .current) -> String {
        switch self {
        case .launchdService(let service):
            return "백그라운드 서비스 \(service.label)"
        case .process(let process):
            return "실행 중인 프로그램 \(process.executablePath) (PID \(process.pid))"
        case .path(let path):
            if !home.isEmpty, path == home || path.hasPrefix(home + "/") {
                return "~" + path.dropFirst(home.count)
            }
            return path
        case .certificate(let cert):
            var text = "인증서 \(cert.subject.commonName ?? cert.sha1)"
            if let date = cert.notBefore {
                let formatter = DateFormatter()
                formatter.locale = Locale(identifier: "en_US_POSIX")
                formatter.timeZone = timeZone
                formatter.dateFormat = "yyyy-MM-dd"
                text += " · 발급일 \(formatter.string(from: date))"
            }
            if cert.adminTrusted || cert.userTrusted { text += " · 시스템 신뢰됨" }
            return text
        case .receipt(let id):
            return "설치 기록 \(id)"
        }
    }
}
