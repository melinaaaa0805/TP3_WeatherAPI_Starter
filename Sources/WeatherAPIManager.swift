import Foundation

final class WeatherAPIManager {
    static let shared = WeatherAPIManager()
    private init() {}

    func run() async {
        print("=== Weather Data Aggregator ===\n")

        // Array de 10 villes
        let cities = [
            City(name: "Paris", latitude: 48.8566, longitude: 2.3522),
            City(name: "London", latitude: 51.5074, longitude: -0.1278),
            City(name: "Tokyo", latitude: 35.6762, longitude: 139.6503),
            City(name: "New York", latitude: 40.7128, longitude: -74.0060),
            City(name: "Sydney", latitude: -33.8688, longitude: 151.2093),
            City(name: "Berlin", latitude: 52.5200, longitude: 13.4050),
            City(name: "Moscow", latitude: 55.7558, longitude: 37.6173),
            City(name: "Dubai", latitude: 25.2048, longitude: 55.2708),
            City(name: "São Paulo", latitude: -23.5505, longitude: -46.6333),
            City(name: "Mumbai", latitude: 19.0760, longitude: 72.8777)
        ]

        // Créer WeatherCache + mesurer temps
        let cache = WeatherCache()
        let start = Date()

        // Appeler fetchMultipleCities
        let results = await fetchMultipleCities(cities, cache: cache)

        var successCount = 0
        var failureCount = 0
        var temps: [(City, Double)] = []

        for (city, result) in results {
            switch result {
            case .success(let weather):
                successCount += 1
                temps.append((city, weather.temperature))
                print("✓ \(city.name): \(weather.temperature)°C, Wind: \(weather.windspeed) km/h")
            case .failure(let error):
                failureCount += 1
                print("✗ \(city.name): Error - \(error)")
            }
        }

        // Statistiques
        let end = Date()
        let elapsed = end.timeIntervalSince(start)

        print("\n=== Statistics ===")
        print("Total cities: \(cities.count)")
        print("Successful: \(successCount)")
        print("Failed: \(failureCount)")

        if !temps.isEmpty {
            let temperatures = temps.map { $0.1 }
            let avg = temperatures.reduce(0, +) / Double(temperatures.count)

            if let max = temps.max(by: { $0.1 < $1.1 }),
               let min = temps.min(by: { $0.1 < $1.1 }) {
                print("Average temperature: \(String(format: "%.1f", avg))°C")
                print("Warmest: \(max.0.name) at \(max.1)°C")
                print("Coldest: \(min.0.name) at \(min.1)°C")
            }
        }

        let stats = await cache.getStats()
        let hitRate = stats.total > 0 ? (Double(stats.hits) / Double(stats.total)) * 100 : 0
        print("\n=== Cache Statistics ===")
        print("Cache hits: \(stats.hits)")
        print("Cache misses: \(stats.misses)")
        print("Hit rate: \(String(format: "%.1f", hitRate))%")

        print("\nExecution time: \(String(format: "%.2f", elapsed))s")

        // Deuxième fetch pour tester le cache
        print("\n=== Bonus: Second fetch (should use cache) ===\n")
        let _ = await fetchMultipleCities(cities, cache: cache)
        let bonusStats = await cache.getStats()
        let bonusHitRate = bonusStats.total > 0 ? (Double(bonusStats.hits) / Double(bonusStats.total)) * 100 : 0
        print("Cache hits: \(bonusStats.hits)")
        print("Cache misses: \(bonusStats.misses)")
        print("Hit rate: \(String(format: "%.1f", bonusHitRate))%")
    }
}