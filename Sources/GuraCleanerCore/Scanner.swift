import Foundation

public protocol FileSystemProbe: Sendable { func itemExists(atPath path: String) -> Bool }   // lstat 기준: 깨진 링크도 true
public protocol ProcessLister: Sendable { func runningProcesses() -> [RunningProcess] }
public protocol LaunchdProbe: Sendable { func isLoaded(_ service: LaunchdService) -> Bool }
public protocol CertificateSource: Sendable { func certificates() -> [CertificateInfo] }
public protocol ReceiptSource: Sendable { func installedReceiptIDs() -> Set<String> }

public struct LocalFileSystem: FileSystemProbe {
    private let root: String
    public init(root: String = "/") { self.root = root }

    public func itemExists(atPath path: String) -> Bool {
        let full = root == "/" ? path : root + path
        // attributesOfItem은 마지막 링크를 따라가지 않는다(lstat). fileExists는 따라가므로 쓰지 않는다.
        return (try? FileManager.default.attributesOfItem(atPath: full)) != nil
    }
}

/// 읽기 전용 탐지기. SafetyGuard를 통과한 내장 목록의 정확한 경로만 보고한다.
public struct Scanner: Sendable {
    private let home: String
    private let fileSystem: any FileSystemProbe
    private let processes: any ProcessLister
    private let launchd: any LaunchdProbe
    private let certificates: any CertificateSource
    private let receipts: any ReceiptSource

    public init(home: String, fileSystem: any FileSystemProbe, processes: any ProcessLister,
                launchd: any LaunchdProbe, certificates: any CertificateSource, receipts: any ReceiptSource) {
        self.home = home; self.fileSystem = fileSystem; self.processes = processes
        self.launchd = launchd; self.certificates = certificates; self.receipts = receipts
    }

    public func scan(_ programs: [SecurityProgram]) -> [ScanResult] {
        let allCerts = certificates.certificates()
        let running = processes.runningProcesses()
        let receiptIDs = receipts.installedReceiptIDs()

        return programs.compactMap { program in
            var items: [FoundItem] = []

            for service in program.launchdServices {
                let plistExists = service.plistPath
                    .flatMap { try? SafetyGuard.validatedPath($0, home: home) }
                    .map { fileSystem.itemExists(atPath: $0) } ?? false
                if plistExists || launchd.isLoaded(service) { items.append(.launchdService(service)) }
            }
            for path in program.processPaths {
                items += running.filter { $0.executablePath == path }.map { .process($0) }
            }
            for raw in program.paths {
                guard let path = try? SafetyGuard.validatedPath(raw, home: home),
                      fileSystem.itemExists(atPath: path) else { continue }
                items.append(.path(path))
            }
            items += CertificateMatching.findMatches(in: allCerts, matchers: program.certificates)
                .map { .certificate($0) }
            items += program.receiptIDs.filter { receiptIDs.contains($0) }.map { .receipt($0) }

            return items.isEmpty ? nil : ScanResult(program: program, items: items)
        }
    }
}
