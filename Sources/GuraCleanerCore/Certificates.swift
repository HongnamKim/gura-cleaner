import Foundation
import CryptoKit
import Security

public enum CertificateError: Error, Equatable { case invalidDER }

extension CertificateInfo {
    public static func parse(der: Data, keychain: KeychainLocation,
                             adminTrusted: Bool = false, userTrusted: Bool = false) throws -> CertificateInfo {
        guard let cert = SecCertificateCreateWithData(nil, der as CFData) else { throw CertificateError.invalidDER }
        let keys = [kSecOIDX509V1SubjectName, kSecOIDX509V1IssuerName, kSecOIDX509V1ValidityNotBefore] as CFArray
        guard let values = SecCertificateCopyValues(cert, keys, nil) as? [String: [String: Any]] else {
            throw CertificateError.invalidDER
        }

        func name(_ oid: CFString) -> DistinguishedName {
            let entries = values[oid as String]?[kSecPropertyKeyValue as String] as? [[String: Any]] ?? []
            let attrs = entries.compactMap { entry -> DNAttribute? in
                guard let label = entry[kSecPropertyKeyLabel as String] as? String,
                      let value = entry[kSecPropertyKeyValue as String] as? String else { return nil }
                return DNAttribute(oid: label, value: value)
            }
            return DistinguishedName(attributes: Set(attrs))
        }

        let notBefore = (values[kSecOIDX509V1ValidityNotBefore as String]?[kSecPropertyKeyValue as String] as? NSNumber)
            .map { Date(timeIntervalSinceReferenceDate: $0.doubleValue) }
        let sha1 = Insecure.SHA1.hash(data: der).map { String(format: "%02X", $0) }.joined()

        return CertificateInfo(sha1: sha1, subject: name(kSecOIDX509V1SubjectName),
                               issuer: name(kSecOIDX509V1IssuerName), notBefore: notBefore, der: der,
                               keychain: keychain, adminTrusted: adminTrusted, userTrusted: userTrusted)
    }
}

public enum CertificateMatching {
    public static func matches(_ cert: CertificateInfo, _ matcher: CertificateMatcher) -> Bool {
        switch matcher {
        case .sha1(let hash): return cert.sha1 == hash
        case .selfSignedSubject(let dn): return cert.isSelfSigned && cert.subject == dn
        }
    }

    /// 매처에 맞는 인증서와, 그 인증서(CA)가 발급한 하위 인증서를 입력 순서대로 돌려준다.
    public static func findMatches(in certs: [CertificateInfo], matchers: [CertificateMatcher]) -> [CertificateInfo] {
        let cas = certs.filter { cert in matchers.contains { matches(cert, $0) } }
        let caSubjects = Set(cas.map(\.subject))
        return certs.filter { cert in
            cas.contains(cert) || (!cert.isSelfSigned && caSubjects.contains(cert.issuer))
        }
    }
}
