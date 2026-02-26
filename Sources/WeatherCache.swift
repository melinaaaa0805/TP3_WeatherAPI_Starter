// TP3 - Weather Data Aggregator
// Thread-Safe Cache with Actor

import Foundation
actor WeatherCache {
    
    private var storage: [String: CurrentWeather] = [:]
    private var hits: Int = 0
    private var misses: Int = 0
    
    func get(_ cityName: String) -> CurrentWeather? {
        if let weather = storage[cityName] {
            hits += 1
            return weather
        } else {
            misses += 1
            return nil
        }
    }
    
    func set(_ weather: CurrentWeather, for cityName: String) {
        storage[cityName] = weather
    }
    
    func getStats() -> (hits: Int, misses: Int, total: Int) {
        return (hits, misses, hits + misses)
    }
}