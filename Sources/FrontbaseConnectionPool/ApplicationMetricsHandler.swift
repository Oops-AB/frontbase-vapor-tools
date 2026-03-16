import Frontbase
import Vapor
import Metrics

public struct ApplicationMetricsHandler: FrontbaseMetricsHandler {
    let metricsFactory: MetricsFactory
    let dimensions: [String: String]

    public init (metricsFactory: MetricsFactory, dimensions: [String : String]) {
        self.metricsFactory = metricsFactory
        self.dimensions = dimensions
    }

    public func collectMetrics (statement: String, duration: Double) {
        metricsFactory.makeTimer (label: "", dimensions: dimensions.map { $0 })
            .recordNanoseconds (Int64 (duration * 1_000_000_000))
    }

    public func `for` (request: Request) -> Self {
        var tags = self.dimensions

        tags["method"] = request.method.rawValue
        tags["path"] = request.route?.path.string
        return ApplicationMetricsHandler (metricsFactory: self.metricsFactory,
                                          dimensions: tags)
    }

    public func with (tags: [String: String]) -> Self {
        return ApplicationMetricsHandler (metricsFactory: self.metricsFactory,
                                          dimensions: self.dimensions.merging (tags) { _, new in new })
    }
}

public extension Application {
    var frontbaseMetricsHandler: ApplicationMetricsHandler? {
        get {
            return self.storage[ApplicationMetricsHandlerKey.self]
        }

        set {
            self.storage[ApplicationMetricsHandlerKey.self] = newValue
        }
    }
}

struct ApplicationMetricsHandlerKey: StorageKey {
    typealias Value = ApplicationMetricsHandler
}
