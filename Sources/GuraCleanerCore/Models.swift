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
    public init(id: String, name: String, vendor: String, summary: String,
                launchdServices: [LaunchdService], processPaths: [String], paths: [String],
                certificates: [CertificateMatcher], receiptIDs: [String]) {
        self.id = id; self.name = name; self.vendor = vendor; self.summary = summary
        self.launchdServices = launchdServices; self.processPaths = processPaths; self.paths = paths
        self.certificates = certificates; self.receiptIDs = receiptIDs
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
         certificate(CertificateInfo), receipt(String)
}

public struct ScanResult: Sendable, Hashable, Identifiable {
    public let program: SecurityProgram
    public let items: [FoundItem]
    public var id: String { program.id }
    public init(program: SecurityProgram, items: [FoundItem]) { self.program = program; self.items = items }
}
