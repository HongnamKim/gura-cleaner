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

        func flatten(_ entries: [[String: Any]]) throws -> Set<DNAttribute> {
            var attrs = Set<DNAttribute>()
            for entry in entries {
                if let type = entry[kSecPropertyKeyType as String] as? String, type == kSecPropertyTypeSection as String {
                    guard let nested = entry[kSecPropertyKeyValue as String] as? [[String: Any]] else {
                        throw CertificateError.invalidDER
                    }
                    attrs.formUnion(try flatten(nested))
                } else if let label = entry[kSecPropertyKeyLabel as String] as? String,
                          let value = entry[kSecPropertyKeyValue as String] as? String {
                    attrs.insert(DNAttribute(oid: label, value: value))
                } else {
                    throw CertificateError.invalidDER
                }
            }
            return attrs
        }

        func name(_ oid: CFString) throws -> DistinguishedName {
            let entries = values[oid as String]?[kSecPropertyKeyValue as String] as? [[String: Any]] ?? []
            let attrs = try flatten(entries)
            guard !attrs.isEmpty else { throw CertificateError.invalidDER }
            return DistinguishedName(attributes: attrs)
        }

        let notBefore = (values[kSecOIDX509V1ValidityNotBefore as String]?[kSecPropertyKeyValue as String] as? NSNumber)
            .map { Date(timeIntervalSinceReferenceDate: $0.doubleValue) }
        let sha1 = Insecure.SHA1.hash(data: der).map { String(format: "%02X", $0) }.joined()

        return CertificateInfo(sha1: sha1, subject: try name(kSecOIDX509V1SubjectName),
                               issuer: try name(kSecOIDX509V1IssuerName), notBefore: notBefore, der: der,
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
    /// 하위 인증서는 issuer DN이 CA와 같고 CA의 공개키로 서명이 검증될 때만 넣는다(안전 규칙 5).
    public static func findMatches(in certs: [CertificateInfo], matchers: [CertificateMatcher]) -> [CertificateInfo] {
        let cas = certs.filter { cert in matchers.contains { matches(cert, $0) } }
        return certs.filter { cert in
            cas.contains(cert) || (!cert.isSelfSigned && cas.contains { isSigned(cert, by: $0) })
        }
    }

    /// cert가 ca의 공개키로 서명됐는지 본다. 신뢰 평가(SecTrust)는 쓰지 않는다.
    /// 발급 인증서 자신에게 걸린 신뢰 설정(trustAsRoot)만으로도 평가가 통과할 수 있기 때문이다.
    static func isSigned(_ cert: CertificateInfo, by ca: CertificateInfo) -> Bool {
        guard cert.issuer == ca.subject,
              let parts = SignedParts(der: cert.der),
              let algorithm = signatureAlgorithms[parts.algorithmOID],
              let caCert = SecCertificateCreateWithData(nil, ca.der as CFData),
              let key = SecCertificateCopyKey(caCert) else { return false }
        return SecKeyVerifySignature(key, algorithm, parts.tbs as CFData, parts.signature as CFData, nil)
    }

    /// 서명 알고리즘 OID(DER 내용 바이트) → SecKeyAlgorithm. 여기 없는 알고리즘은 검증하지 않는다(지우지 않는다).
    private static let signatureAlgorithms: [[UInt8]: SecKeyAlgorithm] = [
        [0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x05]: .rsaSignatureMessagePKCS1v15SHA1,
        [0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x0B]: .rsaSignatureMessagePKCS1v15SHA256,
        [0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x0C]: .rsaSignatureMessagePKCS1v15SHA384,
        [0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x0D]: .rsaSignatureMessagePKCS1v15SHA512,
        [0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x04, 0x03, 0x02]: .ecdsaSignatureMessageX962SHA256,
        [0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x04, 0x03, 0x03]: .ecdsaSignatureMessageX962SHA384,
    ]
}

/// X.509 인증서 DER에서 서명 검증에 필요한 부분만 꺼낸다.
/// Certificate ::= SEQUENCE { tbsCertificate SEQUENCE, signatureAlgorithm SEQUENCE { OID, … }, signatureValue BIT STRING }
struct SignedParts {
    let tbs: Data
    let algorithmOID: [UInt8]
    let signature: Data

    init?(der: Data) {
        let b = [UInt8](der)
        guard let cert = Self.element(b, at: 0, end: b.count), cert.tag == 0x30, cert.whole.upperBound == b.count,
              let tbs = Self.element(b, at: cert.content.lowerBound, end: cert.content.upperBound), tbs.tag == 0x30,
              let alg = Self.element(b, at: tbs.whole.upperBound, end: cert.content.upperBound), alg.tag == 0x30,
              let oid = Self.element(b, at: alg.content.lowerBound, end: alg.content.upperBound), oid.tag == 0x06,
              let sig = Self.element(b, at: alg.whole.upperBound, end: cert.content.upperBound), sig.tag == 0x03,
              sig.whole.upperBound == cert.content.upperBound,
              !sig.content.isEmpty, b[sig.content.lowerBound] == 0 else { return nil }   // 첫 바이트: 남는 비트 수 0
        self.tbs = Data(b[tbs.whole])
        self.algorithmOID = Array(b[oid.content])
        self.signature = Data(b[(sig.content.lowerBound + 1)..<sig.content.upperBound])
    }

    /// start에서 DER 요소 하나를 읽는다. 길이가 end를 넘거나 형식이 어긋나면 nil.
    private static func element(_ b: [UInt8], at start: Int, end: Int) -> (tag: UInt8, whole: Range<Int>, content: Range<Int>)? {
        guard start + 2 <= end else { return nil }
        var i = start + 1
        var length = Int(b[i]); i += 1
        if length & 0x80 != 0 {
            let count = length & 0x7F
            guard (1...4).contains(count), i + count <= end else { return nil }
            length = 0
            for _ in 0..<count { length = (length << 8) | Int(b[i]); i += 1 }
        }
        guard length <= end - i else { return nil }
        return (b[start], start..<(i + length), i..<(i + length))
    }
}
