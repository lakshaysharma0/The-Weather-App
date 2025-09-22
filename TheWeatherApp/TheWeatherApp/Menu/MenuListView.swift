//
//  MenuListView.swift
//  TheWeatherApp
//
//  Created by lakshay sharma on 06/09/25.
//

import Foundation
import UIKit

protocol MenuListViewDelegate: AnyObject{
    func menuListView(_ menuListView: MenuListView, didSelectCountry country: Country)
    func menuListView(_ menuListView: MenuListView, didToggleFavoriteFor country: Country)
}



class MenuListView : UIView {
    
    weak var delegate: MenuListViewDelegate?
    
    private let tableView = UITableView()
    let header = HeaderView()
    
    //View only needs to store the lists that it will display
    private var favoriteCountries: [Country] = []
    private var otherCountries: [Country] = []
    
    override init(frame: CGRect){
        super.init(frame:frame)
        
        self.layer.cornerRadius = 20
        self.layer.masksToBounds = true
        
        
        setupBlurBackground()
        setupHeader()
        setupTableView()
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupBlurBackground(){
        self.backgroundColor = .clear
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        let blurView = UIVisualEffectView(effect: blurEffect)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        insertSubview(blurView, at: 0)
        
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: self.topAnchor),
            blurView.bottomAnchor.constraint(equalTo: self.bottomAnchor),
            blurView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: self.trailingAnchor)
        ])
    }
    
    private func setupHeader(){
        header.translatesAutoresizingMaskIntoConstraints = false
        addSubview(header)
        
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: self.topAnchor),
            header.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            header.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            header.heightAnchor.constraint(equalToConstant: 100)
        ])
    }
    private func setupTableView(){
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CountryCell.self, forCellReuseIdentifier: CountryCell.identifier)
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        
        
        tableView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: header.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: self.bottomAnchor)
        ])
    }
    
    //this is the views main job: take data and display it
    public func configure(with countries: [Country], favoriteCodes: Set<String>) {
        // 1. Filter the full list into two separate, sorted lists
        favoriteCountries = countries
            // Now this works because the parameter is named "favoriteCodes"
            .filter { favoriteCodes.contains($0.code) }
            .sorted { $0.name < $1.name }
        
        otherCountries = countries
            // And this works too
            .filter { !favoriteCodes.contains($0.code) }
            .sorted { $0.name < $1.name }
        
        // 2. Refresh the table to show the changes
        tableView.reloadData()
    }
}



// MARK: - TableViewDataSource and TableViewDelegate methods
extension MenuListView: UITableViewDataSource,UITableViewDelegate{
    
    //TableViewDataSource Functions
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // Section 0 is for favorites
        if section == 0 {
            return favoriteCountries.count
        }
        // Section 1 is for others
        return otherCountries.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CountryCell.identifier, for: indexPath) as? CountryCell else {
            fatalError("Could not dequeue CountryCell")
        }
        // Get the country from the correct section's data source
        let country = (indexPath.section == 0) ? favoriteCountries[indexPath.row] : otherCountries[indexPath.row]
        
        // Check if the current country is in our favorites list
        let isFavorite = favoriteCountries.contains(where: { $0.code == country.code })

        cell.configureCell(with: country.name)
        cell.setFavourite(isFavorite) // Update the star's appearance
        cell.delegate = self
        
        return cell    }
    
    //TableViewDelegate Function
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let country = (indexPath.section == 0) ? favoriteCountries[indexPath.row] : otherCountries[indexPath.row]
        delegate?.menuListView(self, didSelectCountry: country)
    }
}


//CountryCellDelegate Functions
extension MenuListView: CountryCellDelegate{
    
    func didTapFavouriteButton(on cell: CountryCell) {
       
        guard let indexPath = tableView.indexPath(for: cell) else { return }
        
        let country = (indexPath.section == 0) ? favoriteCountries[indexPath.row] : otherCountries[indexPath.row]
        
        // Tell the manager what happened
        delegate?.menuListView(self, didToggleFavoriteFor: country)
    }
    
    
}
