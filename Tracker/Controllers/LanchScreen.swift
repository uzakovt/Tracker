//
//  ViewController.swift
//  Tracker
//
//  Created by Temurbek Uzakov on 10/09/2025.
//

import UIKit

class LaunchScreen: UIViewController {
    
    //MARK: - UI Components
    lazy var logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.image = UIImage(resource: .launchScreenLogo)
        return iv
    }()
    
    //MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    //MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = .ypBlue
        view.addSubview(logoImageView)
        
        NSLayoutConstraint.activate([
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            logoImageView.heightAnchor.constraint(equalToConstant: 95),
            logoImageView.widthAnchor.constraint(equalToConstant: 90),
        ])
    }

}

