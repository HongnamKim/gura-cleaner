import Testing
import Foundation
@testable import GuraCleanerCore

let testCASHA1 = "0869576ACB5E14320312A2D74F8D39B00A9736D1"

@Test func parsesSelfSignedCA() throws {
    let ca = try CertificateInfo.parse(der: fixture("test-ca"), keychain: .system)
    #expect(ca.subject == caDN); #expect(ca.issuer == caDN); #expect(ca.isSelfSigned)
    #expect(ca.sha1 == testCASHA1); #expect(ca.subject.commonName == "GuraCleaner Test CA"); #expect(ca.notBefore != nil)
}
@Test func parsesLeafIssuedByCA() throws {
    let leaf = try CertificateInfo.parse(der: fixture("test-leaf"), keychain: .system)
    #expect(leaf.subject == DistinguishedName(cn: "localhost")); #expect(leaf.issuer == caDN); #expect(!leaf.isSelfSigned)
}
@Test func invalidDERThrows() { #expect(throws: CertificateError.invalidDER) { try CertificateInfo.parse(der: Data([1, 2, 3]), keychain: .system) } }
@Test func sha1MatcherMatchesOnlyThatHash() {
    #expect(CertificateMatching.matches(info(subject: caDN, issuer: caDN, sha1: "AA"), .sha1("AA")))
    #expect(!CertificateMatching.matches(info(subject: caDN, issuer: caDN, sha1: "BB"), .sha1("AA")))
}
@Test func selfSignedSubjectRequiresFullDNAndSelfSigned() {
    let ca = info(subject: caDN, issuer: caDN, sha1: "AA")
    #expect(CertificateMatching.matches(ca, .selfSignedSubject(caDN)))
    #expect(!CertificateMatching.matches(ca, .selfSignedSubject(DistinguishedName(cn: "GuraCleaner Test CA"))))   // O, C 빠짐
    #expect(!CertificateMatching.matches(info(subject: caDN, issuer: DistinguishedName(cn: "Other"), sha1: "CC"), .selfSignedSubject(caDN)))
}
@Test func findMatchesAddsLeavesIssuedByMatchedCAOnly() throws {
    let (ca, leaf) = (try ca(), try leaf())
    let unrelated = info(subject: DistinguishedName(cn: "localhost"), issuer: DistinguishedName(cn: "localhost"), sha1: "CC")
    #expect(Set(CertificateMatching.findMatches(in: [ca, leaf, unrelated], matchers: [.selfSignedSubject(caDN)])) == [ca, leaf])
}
@Test func findMatchesKeepsInputOrderWithoutDuplicates() throws {
    let (ca, leaf) = (try ca(), try leaf())
    let result = CertificateMatching.findMatches(in: [leaf, ca], matchers: [.sha1(testCASHA1), .selfSignedSubject(caDN)])
    #expect(result == [leaf, ca])
}
// 발급 인증서는 issuer DN이 같은 것만으로는 안 되고, 찾은 CA의 공개키로 서명이 검증되어야 한다(안전 규칙 5, 2026-12-08 소유자 결정).
// forged-leaf는 같은 DN의 다른 키로 만든 CA가 서명했다.
@Test func issuedCertificateMustBeSignedByMatchedCAKey() throws {
    let forged = try CertificateInfo.parse(der: fixture("forged-leaf"), keychain: .system)
    #expect(forged.issuer == caDN)
    let (ca, leaf) = (try ca(), try leaf())
    #expect(CertificateMatching.findMatches(in: [ca, forged, leaf], matchers: [.selfSignedSubject(caDN)]) == [ca, leaf])
}
// 2026-12-08 가상 맥 실측 인증서: CrossWeb EX가 설치 때 만든 루트 CA와, 그 CA가 발급한 localhost 인증서.
@Test func realCrossWebEXLocalhostIsFoundWithItsGeneratedRoot() throws {
    let root = try CertificateInfo.parse(der: fixture("crosswebex-root"), keychain: .system)
    let localhost = try CertificateInfo.parse(der: fixture("crosswebex-localhost"), keychain: .system)
    let crossWebEX = try #require(Catalog.programs.first { $0.id == "initech-crosswebex" })
    #expect(CertificateMatching.findMatches(in: [root, localhost], matchers: crossWebEX.certificates) == [root, localhost])
}
@Test func multiValuedRDNKeepsAllAttributesAndDoesNotMatchPartialDN() throws {
    let cert = try CertificateInfo.parse(der: fixture("test-multirdn"), keychain: .system)
    #expect(cert.subject.attributes.count == 4)
    #expect(cert.subject.attributes.contains(DNAttribute(oid: "2.5.4.11", value: "Extra")))
    #expect(!CertificateMatching.matches(cert, .selfSignedSubject(caDN)))
}
