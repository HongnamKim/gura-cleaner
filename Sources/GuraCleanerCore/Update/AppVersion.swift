import Foundation

/// 점으로 나눈 숫자 버전. 비교할 때는 짧은 쪽을 0으로 채운다(0.2 == 0.2.0).
public struct AppVersion: Comparable, Hashable, Sendable, CustomStringConvertible {
    public let components: [Int]

    /// "0.2.0", "v0.2.0"을 받는다. 1~4개의 0 이상 정수만 허용하고 나머지는 nil이다.
    public init?(_ string: String) {
        let body = string.hasPrefix("v") ? String(string.dropFirst()) : string
        let parts = body.split(separator: ".", omittingEmptySubsequences: false)
        guard (1...4).contains(parts.count) else { return nil }
        var numbers: [Int] = []
        for part in parts {
            guard !part.isEmpty, part.allSatisfy({ ("0"..."9").contains($0) }), let n = Int(part) else { return nil }
            numbers.append(n)
        }
        components = numbers
    }

    public var description: String { components.map(String.init).joined(separator: ".") }

    /// 끝의 0을 뗀 성분. 같음 비교와 해시가 같은 기준을 쓰게 한다.
    private var trimmed: [Int] {
        var c = components
        while let last = c.last, last == 0 { c.removeLast() }
        return c
    }

    public static func == (lhs: AppVersion, rhs: AppVersion) -> Bool { lhs.trimmed == rhs.trimmed }

    public func hash(into hasher: inout Hasher) { hasher.combine(trimmed) }

    public static func < (lhs: AppVersion, rhs: AppVersion) -> Bool {
        for i in 0..<max(lhs.components.count, rhs.components.count) {
            let l = i < lhs.components.count ? lhs.components[i] : 0
            let r = i < rhs.components.count ? rhs.components[i] : 0
            if l != r { return l < r }
        }
        return false
    }
}
