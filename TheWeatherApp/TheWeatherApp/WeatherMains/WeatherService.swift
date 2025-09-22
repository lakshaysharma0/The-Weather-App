//
//  WeatherService.swift
//  TheWeatherApp
//
//  Created by lakshay sharma on 06/09/25.
//

import Foundation
import UIKit

class WeatherService{
    private let apiKey = "8a57e6af02f0eed8157835f1ac65e7d5"
    
    func fetchWeather(for city: String) async throws -> WeatherResponse {
        let urlString = "https://api.openweathermap.org/data/2.5/weather?q=\(city)&appid=\(apiKey)&units=metric"
        guard let url = URL(string: urlString) else{
            throw URLError(.badURL)
        }
        
        let (data,response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
        
        return weatherResponse
    }
}

