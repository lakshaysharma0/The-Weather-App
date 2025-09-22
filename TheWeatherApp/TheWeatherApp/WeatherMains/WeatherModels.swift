//
//  WeatherModels.swift
//  TheWeatherApp
//
//  Created by lakshay sharma on 06/09/25.
//

import Foundation

struct WeatherResponse: Codable{
    let main: Main
    let weather: [Weather]
    let name: String
}

struct Main: Codable{
    let temp: Double
    let feels_like: Double
    let humidity: Double
}

struct Weather: Codable{
    let main: String
    let description: String
    let icon: String
}
