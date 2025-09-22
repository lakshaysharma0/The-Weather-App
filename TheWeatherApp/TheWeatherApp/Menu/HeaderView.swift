//
//  HeaderView.swift
//  TheWeatherApp
//
//  Created by lakshay sharma on 11/09/25.
//

import Foundation
import UIKit

class HeaderView: UIView{
    
    let label = UILabel()
    
    override init(frame: CGRect){
        super.init(frame: frame)
        
        backgroundColor = .clear
        
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "LIST OF COUNTRIES"
        
        label.font = .italicSystemFont(ofSize: 25)
        label.textColor = .black
        label.textAlignment = .center
        
        addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: self.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: self.centerYAnchor)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

