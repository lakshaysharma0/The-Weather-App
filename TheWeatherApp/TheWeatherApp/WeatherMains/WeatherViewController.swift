//
//  ViewController.swift
//  TheWeatherApp
//
//  Created by lakshay sharma on 06/09/25.
//

import UIKit

class WeatherViewController: UIViewController {
    
    private let weatherService = WeatherService()
    //MainUI
    private var backgroundImageView = UIImageView()
    private var secondaryBackgroundImageView = UIImageView()
    private let glassBackgroundView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let cityLabel = UILabel()
    private let temperatureLabel = UILabel()
    private let descriptionLabel = UILabel()
    let stackView = UIStackView()
    private let menuButton = UIButton(type: .system)
    
    //Menu
    private let menuView = MenuListView()
    private var menuLeadingConstraint: NSLayoutConstraint!
    private var isMenuVisible = false
    private let menuOverlay = UIView()
    
    //Countries TableData
    public var allCountries: [Country] = []
    private let favoritesKey = "userFavourites"
    private var favoriteCountryCodes: Set<String> = []
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        title = "TheWeatherApp"
        setupUI()
        LayoutUI()
        
        setupMenu()
        
        loadFavourites()
        loadCountries()
        
        menuView.configure(with: allCountries, favoriteCodes: favoriteCountryCodes)

        Task{
            await loadWeather(for: "London")
        }
        
    }
    //UI setup and Layout
    private func setupUI(){
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        glassBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        glassBackgroundView.layer.cornerRadius = 20
        glassBackgroundView.layer.masksToBounds = true
        
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.contentMode = .scaleAspectFill
        secondaryBackgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        secondaryBackgroundImageView.contentMode = .scaleAspectFill
        
        cityLabel.translatesAutoresizingMaskIntoConstraints = false
        cityLabel.font = .systemFont(ofSize: 20, weight: .medium)
        cityLabel.textColor = .white
        cityLabel.shadowColor = UIColor.black.withAlphaComponent(0.4)
        cityLabel.shadowOffset = CGSize(width: 0, height: 2)
        
        temperatureLabel.translatesAutoresizingMaskIntoConstraints = false
        temperatureLabel.font = .systemFont(ofSize: 80, weight: .bold)
        temperatureLabel.textColor = .white
        temperatureLabel.shadowColor = UIColor.black.withAlphaComponent(0.4)
        temperatureLabel.shadowOffset = CGSize(width: 0, height: 2)
                
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = .systemFont(ofSize: 20, weight: .light)
        descriptionLabel.textColor = .white
        descriptionLabel.shadowColor = UIColor.black.withAlphaComponent(0.4)
        descriptionLabel.shadowOffset = CGSize(width: 0, height: 2)
        
        menuButton.translatesAutoresizingMaskIntoConstraints = false
        menuButton.setImage(UIImage(systemName: "line.3.horizontal"), for: .normal)
        menuButton.tintColor = .white
        menuButton.addTarget(self, action: #selector(menuButtonTapped), for: .touchUpInside)
        
        
        view.insertSubview(backgroundImageView, at: 0)
        view.insertSubview(secondaryBackgroundImageView, belowSubview: backgroundImageView)
        view.insertSubview(glassBackgroundView, belowSubview: stackView)
        view.addSubview(stackView)
        stackView.addArrangedSubview(cityLabel)
        stackView.addArrangedSubview(temperatureLabel)
        stackView.addArrangedSubview(descriptionLabel)
        view.addSubview(menuButton)
    }
    private func LayoutUI(){
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 150),
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            glassBackgroundView.topAnchor.constraint(equalTo: stackView.topAnchor, constant: -20),
            glassBackgroundView.bottomAnchor.constraint(equalTo: stackView.bottomAnchor, constant: 20),
            glassBackgroundView.leadingAnchor.constraint(equalTo: stackView.leadingAnchor, constant: -20),
            glassBackgroundView.trailingAnchor.constraint(equalTo: stackView.trailingAnchor, constant: 20),
        ])
        NSLayoutConstraint.activate([
            menuButton.leadingAnchor.constraint(equalTo: view.leadingAnchor,constant: 20),
            menuButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20)
        ])
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            secondaryBackgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            secondaryBackgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            secondaryBackgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            secondaryBackgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
        ])
        
    }
    
    //MENU Setup and layout
    private func setupMenu(){
        
        //SetupOverlay
        menuOverlay.translatesAutoresizingMaskIntoConstraints = false
        menuOverlay.backgroundColor = .black.withAlphaComponent(0.0)
        menuOverlay.isHidden = true
        view.addSubview(menuOverlay)
        
        //Setup MenuView
        menuView.delegate = self
        menuView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(menuView)
        
        //Setup Constraints
        menuLeadingConstraint = menuView.leadingAnchor.constraint(equalTo: view.leadingAnchor , constant: -300)
        menuLeadingConstraint.isActive = true
        
        NSLayoutConstraint.activate([
            menuOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            menuOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            menuOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            menuOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            menuView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            menuView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            menuView.widthAnchor.constraint(equalToConstant: 300)
        ])
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(hideMenu))
        menuOverlay.addGestureRecognizer(tapGesture)
        
        let swipeGesture = UISwipeGestureRecognizer(target: self, action: #selector(hideMenu))
        swipeGesture.direction = .left
        view.addGestureRecognizer(swipeGesture)
        
    }
    
    //Networking code for loading weather Labels
    private func loadWeather(for city: String) async{
        
        self.stackView.alpha = 0.0
        
        do{
            let weatherData = try await weatherService.fetchWeather(for: city)
            cityLabel.text = weatherData.name
            temperatureLabel.text = "\(Int(weatherData.main.temp))°C"
            descriptionLabel.text = weatherData.weather.first?.description.capitalized
            
            
            let mainWeather = weatherData.weather.first?.main ?? "Clear"
            let newImage = backgroundImage(for: mainWeather)
            updateBackground(with: newImage)
            
            UIView.animate(withDuration: 0.5){
                self.stackView.alpha = 1.0
            }
        }catch{
            cityLabel.text = "Error"
            temperatureLabel.text = "--"
            descriptionLabel.text = "Could not load weather. Please try again."
            print("Error fetching weather: \(error)")
            
            UIView.animate(withDuration: 0.5){
                self.stackView.alpha = 1.0
            }
        }
    }
    private func backgroundImage(for weather: String) -> UIImage? {
        let weatherType = weather.lowercased()
        var imageName: String

        switch weatherType {
            case "clear":
                imageName = "sunny-background"
            case "clouds":
                imageName = "cloudy-background"
            case "rain", "drizzle":
                imageName = "rainy-background"
            case "snow":
                imageName = "snowy-background"
            case "thunderstorm":
                imageName = "thunderstorm-background"
            default:
                imageName = "default-background"
        }
        return UIImage(named: imageName)
    }
    
    //MENU Animations
    @objc func menuButtonTapped(){
        isMenuVisible ? hideMenu(): showMenu()
    }
    @objc private func showMenu(){
        isMenuVisible = true
        menuLeadingConstraint.constant = 10
        menuOverlay.isHidden = false
        
        UIView.animate(withDuration: 0.4){
            self.view.layoutIfNeeded()
            self.menuOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        }
    }
    @objc private func hideMenu(){
        isMenuVisible = false
        
        menuLeadingConstraint.constant = -300
        
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: .curveEaseInOut, animations: {
            self.view.layoutIfNeeded()
            self.menuOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.0)
        }, completion: { fininshed in
            self.menuOverlay.isHidden = true
        })
    }
    
    //Background Animations
    private func updateBackground(with newImage: UIImage?){
        self.secondaryBackgroundImageView.image = newImage
        
        UIView.transition(with: self.backgroundImageView, duration: 0.4,options: .transitionCrossDissolve , animations:{
            self.backgroundImageView.image = newImage
        }, completion: nil)
    }
}


//MenuListViewDelegate
extension WeatherViewController: MenuListViewDelegate {
    
    func menuListView(_ menuListView: MenuListView, didSelectCountry country: Country) {
        hideMenu()
        Task {
            await loadWeather(for: country.name)
        }
    }
    func menuListView(_ menuListView: MenuListView, didToggleFavoriteFor country: Country){
        
        if favoriteCountryCodes.contains(country.code){
            favoriteCountryCodes.remove(country.code)
        }else{
            favoriteCountryCodes.insert(country.code)
        }
        
        saveFavourites()
        
        menuView.configure(with: allCountries, favoriteCodes: favoriteCountryCodes)
    }
}


//LoadCountries,sortCountries,saveFavourites,loadFavourites

extension WeatherViewController{
    public func loadCountries(){
        allCountries = [
            Country(name: "United States", code: "US"),
            Country(name: "Innichen", code: "IN"),
            Country(name: "Japan", code: "JP"),
            Country(name: "Germany", code: "DE"),
            Country(name: "Brazil", code: "BR"),
            Country(name: "United Kingdom", code: "GB"),
            Country(name: "Canada", code: "CA"),
            Country(name: "Australia", code: "AU"),
            Country(name: "France", code: "FR"),
            Country(name: "China", code: "CN")
        ]
    }
    private func saveFavourites(){
        let favoritesArray = Array(favoriteCountryCodes)
        
        UserDefaults.standard.set(favoritesArray, forKey: favoritesKey)
    }
    
    private func loadFavourites(){
        let favoritesArray = UserDefaults.standard.array(forKey: favoritesKey) as? [String] ?? []
        favoriteCountryCodes = Set(favoritesArray)
    }
}
