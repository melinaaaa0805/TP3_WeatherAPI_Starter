import Foundation

// API Response Models

struct WeatherResponse: Decodable {
    let latitude: Double
    let longitude: Double
    let current_weather: CurrentWeather
}

struct CurrentWeather: Decodable {
    let temperature: Double
    let windspeed: Double
    let weathercode: Int
}

// City Model

struct City {
    let name: String
    let latitude: Double
    let longitude: Double
}

// Errors

enum WeatherError: Error {
    case invalidURL
    case networkError
    case decodingError
    case invalidResponse
}