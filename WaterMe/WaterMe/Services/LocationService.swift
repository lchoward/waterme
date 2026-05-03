import Foundation
import CoreLocation

struct ResolvedLocation {
    let name: String
    let latitude: Double
    let longitude: Double
}

@MainActor
final class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var isResolving = false
    @Published var lastError: String?

    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation, Error>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func resolveCurrentLocation() async -> ResolvedLocation? {
        isResolving = true
        defer { isResolving = false }

        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            lastError = "Location permission denied. Enable it in Settings or enter your city manually."
            return nil
        default: break
        }

        do {
            let location: CLLocation = try await withCheckedThrowingContinuation { cont in
                self.continuation = cont
                manager.requestLocation()
            }
            let placemark = try await reverseGeocode(location: location)
            let name = [placemark.locality, placemark.administrativeArea]
                .compactMap { $0 }
                .joined(separator: ", ")
            return ResolvedLocation(
                name: name.isEmpty ? "Current Location" : name,
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
            )
        } catch {
            lastError = error.localizedDescription
            return nil
        }
    }

    func resolve(searchText: String) async -> ResolvedLocation? {
        isResolving = true
        defer { isResolving = false }
        do {
            let placemarks = try await CLGeocoder().geocodeAddressString(searchText)
            guard let placemark = placemarks.first, let loc = placemark.location else {
                lastError = "Couldn't find that place."
                return nil
            }
            let name = [placemark.locality, placemark.administrativeArea, placemark.country]
                .compactMap { $0 }
                .joined(separator: ", ")
            return ResolvedLocation(
                name: name.isEmpty ? searchText : name,
                latitude: loc.coordinate.latitude,
                longitude: loc.coordinate.longitude
            )
        } catch {
            lastError = error.localizedDescription
            return nil
        }
    }

    private func reverseGeocode(location: CLLocation) async throws -> CLPlacemark {
        let placemarks = try await CLGeocoder().reverseGeocodeLocation(location)
        guard let first = placemarks.first else {
            throw NSError(domain: "LocationService", code: 1)
        }
        return first
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        Task { @MainActor in
            if let loc = locations.last {
                self.continuation?.resume(returning: loc)
                self.continuation = nil
            }
        }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        Task { @MainActor in
            self.continuation?.resume(throwing: error)
            self.continuation = nil
        }
    }
}
