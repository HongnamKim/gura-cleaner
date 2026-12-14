// 업데이트 서명 키 도구. 실행: swift scripts/update-key.swift <명령>
// 명령: generate | public-key | sign <파일> | verify <파일> | selftest
// 개인 키는 로그인 키체인의 일반 암호 항목에만 둔다(파일로 남기지 않고, security 명령 인자로도 넘기지 않는다).
import CryptoKit
import Foundation
import Security

// 영어 이름을 HoaxCleaner로 바꾼(2026-12-14) 뒤에도 개인 키가 이 이름으로 저장되어 있어 그대로 둔다.
let service = "io.github.hongnamkim.guracleaner.update-signing"
let account = "ed25519"

func fail(_ message: String, code: Int32 = 1) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(code)
}

func usage() -> Never {
    fail("사용법: swift scripts/update-key.swift generate | public-key | sign <파일> | verify <파일> | selftest", code: 2)
}

func baseQuery() -> [String: Any] {
    [kSecClass as String: kSecClassGenericPassword,
     kSecAttrService as String: service,
     kSecAttrAccount as String: account]
}

/// 개인 키 <-> 키체인에 저장하는 문자열(rawRepresentation의 base64, UTF-8). generate/loadKey/selftest가 같이 쓴다.
func encodeKey(_ key: Curve25519.Signing.PrivateKey) -> Data {
    Data(key.rawRepresentation.base64EncodedString().utf8)
}

func decodeKey(_ data: Data) -> Curve25519.Signing.PrivateKey? {
    guard let text = String(data: data, encoding: .utf8),
          let raw = Data(base64Encoded: text.trimmingCharacters(in: .whitespacesAndNewlines))
    else { return nil }
    return try? Curve25519.Signing.PrivateKey(rawRepresentation: raw)
}

/// 항목이 있는지만 확인한다. 비밀 값은 읽지 않는다.
func keyExists() -> Bool {
    var query = baseQuery()
    query[kSecReturnAttributes as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    let status = SecItemCopyMatching(query as CFDictionary, nil)
    if status == errSecItemNotFound { return false }
    guard status == errSecSuccess else { fail("키체인을 확인하지 못했습니다 (오류 \(status))") }
    return true
}

/// 저장된 개인 키를 읽는다. 항목이 없으면 nil.
func loadKey() -> Curve25519.Signing.PrivateKey? {
    var query = baseQuery()
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    if status == errSecItemNotFound { return nil }
    guard status == errSecSuccess, let data = item as? Data else {
        fail("키체인에서 서명 키를 읽지 못했습니다 (오류 \(status))")
    }
    guard let key = decodeKey(data) else { fail("키체인의 서명 키 형식이 올바르지 않습니다") }
    return key
}

func requireKey() -> Curve25519.Signing.PrivateKey {
    guard let key = loadKey() else {
        fail("키체인에 서명 키가 없습니다. 먼저 generate를 실행하세요")
    }
    return key
}

func publicKeyBase64(_ key: Curve25519.Signing.PrivateKey) -> String {
    key.publicKey.rawRepresentation.base64EncodedString()
}

func readFile(_ path: String) -> Data {
    guard let data = FileManager.default.contents(atPath: path) else { fail("파일을 읽지 못했습니다: \(path)") }
    return data
}

/// 서명(base64)이 공개 키(base64)로 data에 맞는지 확인한다.
func isValid(_ data: Data, signature: String, publicKey: String) -> Bool {
    guard let sig = Data(base64Encoded: signature.trimmingCharacters(in: .whitespacesAndNewlines)), sig.count == 64,
          let raw = Data(base64Encoded: publicKey.trimmingCharacters(in: .whitespacesAndNewlines)), raw.count == 32,
          let key = try? Curve25519.Signing.PublicKey(rawRepresentation: raw)
    else { return false }
    return key.isValidSignature(sig, for: data)
}

func selftest() {
    let key = Curve25519.Signing.PrivateKey()
    let data = Data("selftest".utf8)
    guard let sig = try? key.signature(for: data).base64EncodedString() else { fail("selftest 실패: 서명") }
    let pub = publicKeyBase64(key)
    guard isValid(data, signature: sig + "\n", publicKey: pub) else { fail("selftest 실패: 서명 확인") }
    guard !isValid(Data("other".utf8), signature: sig, publicKey: pub) else { fail("selftest 실패: 변조 거부") }
    guard !isValid(data, signature: "abc", publicKey: pub) else { fail("selftest 실패: 틀린 서명 거부") }
    // 키체인 저장 형식(base64 문자열의 UTF-8)도 왕복해 본다.
    guard let back = decodeKey(encodeKey(key)), publicKeyBase64(back) == pub else { fail("selftest 실패: 키 저장 형식") }
    print("selftest ok")
}

let args = CommandLine.arguments
guard args.count >= 2 else { usage() }

switch args[1] {
case "generate":
    guard args.count == 2 else { usage() }
    if keyExists() { fail("이미 서명 키가 있습니다") }
    let key = Curve25519.Signing.PrivateKey()
    // 신뢰하는 앱 목록을 빈 채로 만든다. 기본값은 만든 프로그램(swift-frontend)을 신뢰해서,
    // 이후 어떤 swift 스크립트든 묻지 않고 키를 읽을 수 있기 때문이다. SecAccessCreate는 deprecated지만 이 용도로 쓸 수 있는 유일한 API다.
    var access: SecAccess?
    guard SecAccessCreate("구라청소기 업데이트 서명 키" as CFString, [] as CFArray, &access) == errSecSuccess, let access else {
        fail("키체인 접근 권한을 만들지 못했습니다")
    }
    var attrs = baseQuery()
    attrs[kSecValueData as String] = encodeKey(key)
    attrs[kSecAttrAccess as String] = access
    let status = SecItemAdd(attrs as CFDictionary, nil)
    if status == errSecDuplicateItem { fail("이미 서명 키가 있습니다") }
    guard status == errSecSuccess else { fail("키체인에 저장하지 못했습니다 (오류 \(status))") }
    print(publicKeyBase64(key))
    print("키체인 창이 뜨면 \"허용\"을 누르세요. \"항상 허용\"은 누르지 마세요(swift-frontend가 신뢰 목록에 들어갑니다).")
case "public-key":
    guard args.count == 2 else { usage() }
    print(publicKeyBase64(requireKey()))
case "sign":
    guard args.count == 3 else { usage() }
    let key = requireKey()
    guard let sig = try? key.signature(for: readFile(args[2])).base64EncodedString() else { fail("서명하지 못했습니다") }
    do { try Data((sig + "\n").utf8).write(to: URL(fileURLWithPath: args[2] + ".sig")) } catch { fail("서명 파일을 쓰지 못했습니다: \(error)") }
case "verify":
    guard args.count == 3 else { usage() }
    let key = requireKey()
    let sigText = String(data: readFile(args[2] + ".sig"), encoding: .utf8) ?? ""
    if isValid(readFile(args[2]), signature: sigText, publicKey: publicKeyBase64(key)) {
        print("서명이 맞습니다")
    } else {
        fail("서명이 맞지 않습니다")
    }
case "selftest":
    guard args.count == 2 else { usage() }
    selftest()
default:
    usage()
}
