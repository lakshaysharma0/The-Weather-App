//
//  CountryCell.swift
//  TheWeatherApp
//
//  Created by lakshay sharma on 06/09/25.
//

import Foundation
import UIKit

protocol CountryCellDelegate: AnyObject{
    func didTapFavouriteButton(on cell: CountryCell)
}

class CountryCell: UITableViewCell {
    static let identifier = "CountryCell"
    
    weak var delegate: CountryCellDelegate?
    
    var nameLabel = UILabel()
    let favouriteButton = UIButton()
    var isFavourite: Bool = false
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?){
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        self.backgroundColor = .clear
        self.contentView.backgroundColor = .clear
        
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = .systemFont(ofSize: 17, weight: .light)
        nameLabel.textColor = .label
        
        favouriteButton.translatesAutoresizingMaskIntoConstraints = false
        favouriteButton.setImage(UIImage(systemName: "star"), for: .normal)
        favouriteButton.tintColor = .systemYellow
        
        favouriteButton.addTarget(self, action: #selector(favouriteButtonTapped), for: .touchUpInside)
        
        contentView.addSubview(nameLabel)
        contentView.addSubview(favouriteButton)
        
        NSLayoutConstraint.activate([
            nameLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nameLabel.trailingAnchor.constraint(equalTo: favouriteButton.leadingAnchor, constant: -8),
            
            favouriteButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            favouriteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            favouriteButton.widthAnchor.constraint(equalToConstant: 44),
            favouriteButton.heightAnchor.constraint(equalToConstant: 44)
        ])
        
    }
    
    func configureCell(with name: String){
        nameLabel.text = name
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc func favouriteButtonTapped(){
        delegate?.didTapFavouriteButton(on: self)
    }
    
    public func setFavourite(_ isFavourite: Bool){
        let imageName = isFavourite ? "star.fill" : "star"
        favouriteButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
}
