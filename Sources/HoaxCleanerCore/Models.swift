import Foundation

public enum LaunchdDomain: String, Sendable, Hashable { case system, user }   // user = gui/<uid>

public struct LaunchdService: Sendable, Hashable {
    public let label: String
    public let domain: LaunchdDomain
    public let plistPath: String?
    public init(label: String, domain: LaunchdDomain, plistPath: String?) {
        self.label = label; self.domain = domain; self.plistPath = plistPath
    }
}

public struct DNAttribute: Sendable, Hashable {
    public let oid: String
    public let value: String
    public init(oid: String, value: String) { self.oid = oid; self.value = value }
}

public struct DistinguishedName: Sendable, Hashable {
    public let attributes: Set<DNAttribute>

    public init(attributes: Set<DNAttribute>) { self.attributes = attributes }

    /// nil인 항목은 넣지 않는다.
    public init(cn: String? = nil, o: String? = nil, ou: String? = nil, l: String? = nil,
                st: String? = nil, c: String? = nil, email: String? = nil) {
        let pairs: [(String, String?)] = [
            ("2.5.4.3", cn), ("2.5.4.10", o), ("2.5.4.11", ou), ("2.5.4.7", l),
            ("2.5.4.8", st), ("2.5.4.6", c), ("1.2.840.113549.1.9.1", email),
        ]
        self.attributes = Set(pairs.compactMap { oid, value in
            value.map { DNAttribute(oid: oid, value: $0) }
        })
    }

    public var commonName: String? {
        attributes.first { $0.oid == "2.5.4.3" }?.value
    }
}

public enum CertificateMatcher: Sendable, Hashable {
    case sha1(String)                       // 대문자 16진수 40자, 콜론 없음
    case selfSignedSubject(DistinguishedName)
}

/// 보안 프로그램이 네트워크 서비스의 프록시 예외 목록에 넣는 값.
public struct ProxyBypassEntry: Sendable, Hashable {
    public let value: String
    /// true면 같은 프로그램의 다른 흔적이 함께 있을 때만 찾는다. 사용자가 직접 넣었을 수도 있는 값이다.
    public let onlyWithOtherTraces: Bool
    public init(_ value: String, onlyWithOtherTraces: Bool = false) {
        self.value = value; self.onlyWithOtherTraces = onlyWithOtherTraces
    }
}

/// 네트워크 서비스 하나(현재 위치)의 이름과 프록시 예외 목록.
public struct NetworkServiceProxy: Sendable, Hashable {
    public let service: String
    public let exceptions: [String]
    public init(service: String, exceptions: [String]) { self.service = service; self.exceptions = exceptions }
}

/// 프록시 예외 목록에서 찾은 값. 목록을 다시 쓸 때 쓰려고 찾은 때의 목록 전체를 같이 갖는다.
public struct ProxyBypassFinding: Sendable, Hashable {
    public let service: String
    public let entry: String
    public let currentExceptions: [String]
    public init(service: String, entry: String, currentExceptions: [String]) {
        self.service = service; self.entry = entry; self.currentExceptions = currentExceptions
    }
}

public struct SecurityProgram: Sendable, Hashable, Identifiable {
    public let id: String
    public let name: String
    public let vendor: String
    public let summary: String
    public let launchdServices: [LaunchdService]
    public let processPaths: [String]
    public let paths: [String]
    public let certificates: [CertificateMatcher]
    public let receiptIDs: [String]
    /// macOS 방화벽(socketfilterfw)에 예외로 등록된 앱의 정확한 경로.
    public let firewallApps: [String]
    public let proxyBypassEntries: [ProxyBypassEntry]
    /// 설치가 바꾼 것 중 지워서 되돌릴 수 없어 화면에 안내만 하는 내용.
    public let notice: String?
    public init(id: String, name: String, vendor: String, summary: String,
                launchdServices: [LaunchdService], processPaths: [String], paths: [String],
                certificates: [CertificateMatcher], receiptIDs: [String],
                firewallApps: [String] = [], proxyBypassEntries: [ProxyBypassEntry] = [], notice: String? = nil) {
        self.id = id; self.name = name; self.vendor = vendor; self.summary = summary
        self.launchdServices = launchdServices; self.processPaths = processPaths; self.paths = paths
        self.certificates = certificates; self.receiptIDs = receiptIDs
        self.firewallApps = firewallApps; self.proxyBypassEntries = proxyBypassEntries; self.notice = notice
    }
}

public enum KeychainLocation: Sendable, Hashable {
    case system                              // path == "/Library/Keychains/System.keychain"
    case login(path: String)

    public var path: String {
        switch self {
        case .system: return "/Library/Keychains/System.keychain"
        case .login(let path): return path
        }
    }
}

public struct CertificateInfo: Sendable, Hashable {
    public let sha1: String
    public let subject: DistinguishedName
    public let issuer: DistinguishedName
    public let notBefore: Date?
    public let der: Data
    public let keychain: KeychainLocation
    public let adminTrusted: Bool
    public let userTrusted: Bool
    public var isSelfSigned: Bool { subject == issuer }
    public init(sha1: String, subject: DistinguishedName, issuer: DistinguishedName, notBefore: Date?,
                der: Data, keychain: KeychainLocation, adminTrusted: Bool, userTrusted: Bool) {
        self.sha1 = sha1; self.subject = subject; self.issuer = issuer; self.notBefore = notBefore
        self.der = der; self.keychain = keychain
        self.adminTrusted = adminTrusted; self.userTrusted = userTrusted
    }
}

public struct RunningProcess: Sendable, Hashable {
    public let pid: Int32
    public let executablePath: String
    public init(pid: Int32, executablePath: String) { self.pid = pid; self.executablePath = executablePath }
}

public enum FoundItem: Sendable, Hashable {
    case launchdService(LaunchdService), process(RunningProcess), path(String),
         certificate(CertificateInfo), receipt(String),
         /// 사용자 권한으로는 있는지 볼 수 없는 위치(root 홈 등)의 목록 경로. 다른 흔적이 있을 때만 넣는다.
         uncheckedPath(String),
         firewallApp(String), proxyBypass(ProxyBypassFinding)
}

public struct ScanResult: Sendable, Hashable, Identifiable {
    public let program: SecurityProgram
    public let items: [FoundItem]
    public var id: String { program.id }
    public init(program: SecurityProgram, items: [FoundItem]) { self.program = program; self.items = items }
}
