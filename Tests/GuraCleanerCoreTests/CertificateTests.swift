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
@Test func findMatchesAddsLeavesIssuedByMatchedCAOnly() {
    let ca = info(subject: caDN, issuer: caDN, sha1: "AA")
    let leaf = info(subject: DistinguishedName(cn: "localhost"), issuer: caDN, sha1: "BB")
    let unrelated = info(subject: DistinguishedName(cn: "localhost"), issuer: DistinguishedName(cn: "localhost"), sha1: "CC")
    #expect(Set(CertificateMatching.findMatches(in: [ca, leaf, unrelated], matchers: [.selfSignedSubject(caDN)])) == [ca, leaf])
}
@Test func findMatchesKeepsInputOrderWithoutDuplicates() {
    let ca = info(subject: caDN, issuer: caDN, sha1: "AA")
    let leaf = info(subject: DistinguishedName(cn: "localhost"), issuer: caDN, sha1: "BB")
    let result = CertificateMatching.findMatches(in: [leaf, ca], matchers: [.sha1("AA"), .selfSignedSubject(caDN)])
    #expect(result == [leaf, ca])
}
@Test func multiValuedRDNKeepsAllAttributesAndDoesNotMatchPartialDN() throws {
    let cert = try CertificateInfo.parse(der: fixture("test-multirdn"), keychain: .system)
    #expect(cert.subject.attributes.count == 4)
    #expect(cert.subject.attributes.contains(DNAttribute(oid: "2.5.4.11", value: "Extra")))
    #expect(!CertificateMatching.matches(cert, .selfSignedSubject(caDN)))
}
