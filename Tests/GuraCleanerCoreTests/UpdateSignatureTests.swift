import CryptoKit
import Foundation
import Testing
@testable import GuraCleanerCore

private let sampleData = Data("업데이트 zip 바이트".utf8)

private func sign(_ data: Data, with key: Curve25519.Signing.PrivateKey) throws -> String {
    try key.signature(for: data).base64EncodedString() + "\n"
}

@Test func validSignatureAccepted() throws {
    let key = Curve25519.Signing.PrivateKey()
    let sig = try sign(sampleData, with: key)
    let pub = key.publicKey.rawRepresentation.base64EncodedString()
    #expect(UpdateSignature.isValid(sampleData, signature: sig, publicKey: pub))
}

@Test func tamperedDataRejected() throws {
    let key = Curve25519.Signing.PrivateKey()
    let sig = try sign(sampleData, with: key)
    let pub = key.publicKey.rawRepresentation.base64EncodedString()
    var tampered = sampleData
    tampered[0] ^= 0x01
    #expect(!UpdateSignature.isValid(tampered, signature: sig, publicKey: pub))
}

@Test func wrongKeyRejected() throws {
    let key = Curve25519.Signing.PrivateKey()
    let other = Curve25519.Signing.PrivateKey()
    let sig = try sign(sampleData, with: key)
    let pub = other.publicKey.rawRepresentation.base64EncodedString()
    #expect(!UpdateSignature.isValid(sampleData, signature: sig, publicKey: pub))
}

@Test func garbageRejected() throws {
    let key = Curve25519.Signing.PrivateKey()
    let sig = try sign(sampleData, with: key)
    let pub = key.publicKey.rawRepresentation.base64EncodedString()
    #expect(!UpdateSignature.isValid(sampleData, signature: "abc", publicKey: pub))
    #expect(!UpdateSignature.isValid(sampleData, signature: sig, publicKey: ""))
    let short = Data(try key.signature(for: sampleData).prefix(63)).base64EncodedString()
    #expect(!UpdateSignature.isValid(sampleData, signature: short, publicKey: pub))
}

// 앱에 넣은 실제 공개 키가 다른 키의 서명을 받아들이지 않는지 지킨다.
@Test func shippedKeyRejectsOtherKeys() throws {
    let key = Curve25519.Signing.PrivateKey()
    let sig = try sign(sampleData, with: key)
    #expect(!UpdateSignature.isValid(sampleData, signature: sig, publicKey: UpdateKeys.publicKey))
}

@Test func shippedKeyIsARealKey() throws {
    // 0으로 채운 키는 위조 서명을 받아들일 수 있으므로, 앱에 넣은 키가 진짜 32바이트 키인지 확인한다.
    let raw = try #require(Data(base64Encoded: UpdateKeys.publicKey))
    #expect(raw.count == 32)
    #expect(raw.contains { $0 != 0 })
    _ = try Curve25519.Signing.PublicKey(rawRepresentation: raw)
}
