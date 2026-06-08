import Foundation
import CoreLocation

final class PrayerTimeService: NSObject, CLLocationManagerDelegate {

    static let shared = PrayerTimeService()

    private let locationManager = CLLocationManager()
    private var locationContinuation: CheckedContinuation<CLLocationCoordinate2D, Error>?

    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = 1000
    }

    // MARK: - Public API

    /// Refreshes cached prayer times when stale or missing.
    func refreshTodayIfNeeded() async {
        _ = try? await getPrayerTimes(for: Date())
    }

    /// Returns today's prayer times, fetching from the network when needed.
    func prayerTimesForToday() async -> PrayerTimes? {
        try? await getPrayerTimes(for: Date())
    }

    /// Fetches prayer times for a given date and location. Uses cached data if available and fresh.
    func getPrayerTimes(for date: Date) async throws -> PrayerTimes {
        // Check cache first
        if let cached = getCachedPrayerTimes(), isCache(fresh: cached.date) {
            return cached.times
        }

        // Request location
        let coordinate = try await requestLocation()

        // Fetch from API
        let times = try await fetchFromAPI(date: date, coordinate: coordinate)

        // Cache result
        cachePrayerTimes(times, for: date)

        return times
    }

    // MARK: - Location

    func requestLocationPermission() {
        let status = locationManager.authorizationStatus
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            break
        case .authorizedWhenInUse, .authorizedAlways:
            break
        @unknown default:
            break
        }

    }

    private func requestLocation() async throws -> CLLocationCoordinate2D {
        let status = locationManager.authorizationStatus

        guard status == .authorizedWhenInUse || status == .authorizedAlways else {
            throw PrayerTimeError.locationDenied
        }

        return try await withCheckedThrowingContinuation { continuation in
            self.locationContinuation = continuation
            self.locationManager.requestLocation()
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let location = locations.last else { return }
        locationContinuation?.resume(returning: location.coordinate)
        locationContinuation = nil
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        locationContinuation?.resume(throwing: PrayerTimeError.locationFailed)
        locationContinuation = nil
    }

    // MARK: - API

    private func fetchFromAPI(
        date: Date,
        coordinate: CLLocationCoordinate2D
    ) async throws -> PrayerTimes {
        let timestamp = Int(date.timeIntervalSince1970)
        let method = 2 // ISNA method

        let urlString = "https://api.aladhan.com/v1/timings/\(timestamp)"
            + "?latitude=\(coordinate.latitude)"
            + "&longitude=\(coordinate.longitude)"
            + "&method=\(method)"

        guard let url = URL(string: urlString) else {
            throw PrayerTimeError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw PrayerTimeError.apiError
        }

        let decoder = JSONDecoder()
        let result = try decoder.decode(AladhanResponse.self, from: data)

        return PrayerTimes(
            fajr: result.data.timings.fajr,
            dhuhr: result.data.timings.dhuhr,
            asr: result.data.timings.asr,
            maghrib: result.data.timings.maghrib,
            isha: result.data.timings.isha,
            date: Calendar.current.startOfDay(for: date)
        )
    }

    // MARK: - Caching

    private struct CachedPrayerTimes: Codable {
        let date: Date
        let times: PrayerTimes
    }

    private func getCachedPrayerTimes() -> CachedPrayerTimes? {
        guard let data = UserDefaults.standard.data(forKey: "bilal_prayer_times") else {
            return nil
        }

        let decoder = JSONDecoder()
        if let cached = try? decoder.decode(CachedPrayerTimes.self, from: data) {
            return cached
        }

        return nil
    }

    private func cachePrayerTimes(_ times: PrayerTimes, for date: Date) {
        let cached = CachedPrayerTimes(date: Date(), times: times)

        let encoder = JSONEncoder()
        if let data = try? encoder.encode(cached) {
            UserDefaults.standard.set(data, forKey: "bilal_prayer_times")
        }
    }

    private func isCache(fresh cachedAt: Date) -> Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let cachedDate = calendar.startOfDay(for: cachedAt)
        return today == cachedDate
    }
}

// MARK: - Models

struct PrayerTimes: Codable {
    let fajr: String
    let dhuhr: String
    let asr: String
    let maghrib: String
    let isha: String
    let date: Date
}

enum PrayerTimeError: LocalizedError {
    case locationDenied
    case locationFailed
    case invalidURL
    case apiError

    var errorDescription: String? {
        switch self {
        case .locationDenied:
            return "Location permission denied"
        case .locationFailed:
            return "Failed to get location"
        case .invalidURL:
            return "Invalid URL"
        case .apiError:
            return "API error"
        }
    }
}

// MARK: - Aladhan API Models

private struct AladhanResponse: Decodable {
    let data: AladhanData
}

private struct AladhanData: Decodable {
    let timings: AladhanTimings
}

private struct AladhanTimings: Decodable {
    let fajr: String
    let dhuhr: String
    let asr: String
    let maghrib: String
    let isha: String

    enum CodingKeys: String, CodingKey {
        case fajr = "Fajr"
        case dhuhr = "Dhuhr"
        case asr = "Asr"
        case maghrib = "Maghrib"
        case isha = "Isha"
    }
}
