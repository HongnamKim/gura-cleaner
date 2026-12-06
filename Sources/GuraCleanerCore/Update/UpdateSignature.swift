import CryptoKit
import Foundation

/// 업데이트 zip의 Ed25519 서명을 확인한다.
public enum UpdateSignature {
    /// signature: 64바이트 서명의 base64(앞뒤 공백·줄바꿈 허용). publicKey: 32바이트 공개 키의 base64. 해석 실패는 false.
    public static func isValid(_ data: Data, signature: String, publicKey: String) -> Bool {
        guard let sig = Data(base64Encoded: signature.trimmingCharacters(in: .whitespacesAndNewlines)),
              sig.count == 64,
              let keyBytes = Data(base64Encoded: publicKey.trimmingCharacters(in: .whitespacesAndNewlines)),
              keyBytes.count == 32,
              let key = try? Curve25519.Signing.PublicKey(rawRepresentation: keyBytes)
        else { return false }
        return key.isValidSignature(sig, for: data)
    }
}

public enum UpdateKeys {
    /// Task 3에서 실제 공개 키로 바꾼다. 그 전에는 빈 문자열이라 모든 업데이트가 거부된다(안전한 기본값).
    public static let publicKey = ""
}
