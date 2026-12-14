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
    /// 소유자의 업데이트 서명 키(로그인 키체인)에 짝이 되는 공개 키. `swift scripts/update-key.swift public-key`의 출력과 같아야 한다.
    public static let publicKey = "8WMSu0yFITIxTexb2OwA5+aRAvhf5/zuL1vL9+Lwno4="
}
