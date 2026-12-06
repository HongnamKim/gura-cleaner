import Foundation
@testable import GuraCleanerCore

func fixture(_ name: String) -> Data {
    let url = Bundle.module.url(forResource: name, withExtension: "der", subdirectory: "Fixtures")!
    return try! Data(contentsOf: url)
}

func ca() throws -> CertificateInfo { try CertificateInfo.parse(der: fixture("test-ca"), keychain: .system) }
func leaf() throws -> CertificateInfo { try CertificateInfo.parse(der: fixture("test-leaf"), keychain: .system) }

func info(subject: DistinguishedName, issuer: DistinguishedName, sha1: String,
          keychain: KeychainLocation = .system, adminTrusted: Bool = false,
          userTrusted: Bool = false, notBefore: Date? = nil) -> CertificateInfo {
    CertificateInfo(sha1: sha1, subject: subject, issuer: issuer, notBefore: notBefore, der: Data(),
                    keychain: keychain, adminTrusted: adminTrusted, userTrusted: userTrusted)
}

let caDN = DistinguishedName(cn: "GuraCleaner Test CA", o: "GuraCleaner Test", c: "KR")
let astxDN = DistinguishedName(cn: "ASTxLocalCA", o: "AhnLab ASTx")

final class Box<T>: @unchecked Sendable {
    var value: T
    init(_ value: T) { self.value = value }
}
