//
//  ErrorView.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//  Error state view with retry option
//

import UIKit

final class ErrorView: UIView {
    var onRetryTapped: (() -> Void)?
    
    private let errorImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "exclamationmark.triangle")
        imageView.tintColor = .systemRed
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.numberOfLines = 0
        return label
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.numberOfLines = 0
        return label
    }()
    
    private lazy var retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(Constants.Buttons.retry, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = Constants.UI.cornerRadius
        button.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
        return button
    }()
    
    init(error: Error) {
        super.init(frame: .zero)
        configure(with: error)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .systemBackground
        
        addSubview(errorImageView)
        addSubview(errorLabel)
        addSubview(messageLabel)
        addSubview(retryButton)
        
        NSLayoutConstraint.activate([
            errorImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            errorImageView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -100),
            errorImageView.widthAnchor.constraint(equalToConstant: 80),
            errorImageView.heightAnchor.constraint(equalToConstant: 80),
            
            errorLabel.topAnchor.constraint(equalTo: errorImageView.bottomAnchor, constant: 20),
            errorLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 30),
            errorLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -30),
            
            messageLabel.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 8),
            messageLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 30),
            messageLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -30),
            
            retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 30),
            retryButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            retryButton.widthAnchor.constraint(equalToConstant: 120),
            retryButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    private func configure(with error: Error) {
        if let networkError = error as? NetworkError {
            switch networkError {
            case .noInternetConnection:
                errorLabel.text = Constants.Error.noInternetTitle
                messageLabel.text = Constants.Error.noInternetMessage
            case .invalidURL, .invalidResponse:
                errorLabel.text = Constants.Error.somethingWentWrong
                messageLabel.text = Constants.Error.unableToConnect
            case .decodingError:
                errorLabel.text = Constants.Error.dataErrorTitle
                messageLabel.text = Constants.Error.unableToProcess
            case .serverError(let code):
                errorLabel.text = Constants.Error.serverErrorTitle
                messageLabel.text = "Server returned error code: \(code). Please try again later."
            case .unknown:
                errorLabel.text = Constants.Error.genericTitle
                messageLabel.text = error.localizedDescription
            }
        } else {
            errorLabel.text = Constants.Error.genericTitle
            messageLabel.text = error.localizedDescription
        }
    }
    
    func updateError(_ error: Error) {
        configure(with: error)
    }
    
    @objc private func retryTapped() {
        onRetryTapped?()
    }
}

