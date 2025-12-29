//
//  ProductDetailViewController.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//

import UIKit

//  Product Detail View Controller
final class ProductDetailViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var productImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var brandLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var stockLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var specsStackView: UIStackView!
    
    // MARK: - Properties
    var viewModel: ProductDetailViewModel!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureWithViewModel()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = Constants.Navigation.productDetailsTitle
        view.backgroundColor = .systemBackground
        
        productImageView.layer.cornerRadius = Constants.UI.cornerRadius
        productImageView.clipsToBounds = true
        productImageView.contentMode = .scaleAspectFill
        
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 0
        
        brandLabel.font = .systemFont(ofSize: 16, weight: .medium)
        brandLabel.textColor = .secondaryLabel
        
        categoryLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        categoryLabel.textColor = .systemBlue
        
        priceLabel.font = .systemFont(ofSize: 28, weight: .bold)
        priceLabel.textColor = .systemGreen
        
        stockLabel.font = .systemFont(ofSize: 14, weight: .regular)
        stockLabel.textColor = .secondaryLabel
        
        ratingLabel.font = .systemFont(ofSize: 16, weight: .medium)
        ratingLabel.textColor = .label
        
        descriptionLabel.font = .systemFont(ofSize: 16, weight: .regular)
        descriptionLabel.textColor = .label
        descriptionLabel.numberOfLines = 0
    }
    
    private func configureWithViewModel() {
        guard viewModel != nil else { return }
        
        titleLabel.text = viewModel.title
        brandLabel.text = viewModel.brand
        categoryLabel.text = viewModel.category
        priceLabel.text = viewModel.price
        stockLabel.text = viewModel.stock
        ratingLabel.text = viewModel.rating
        descriptionLabel.text = viewModel.description
        
        let placeholder = UIImage(systemName: Constants.Images.placeholder)
        productImageView.loadImage(from: viewModel.imageURL, placeholder: placeholder)
        
        configureSpecs()
    }
    
    private func configureSpecs() {
        // Clear existing specs
        specsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let specs = viewModel.specs
        if specs.isEmpty {
            specsStackView.isHidden = true
        } else {
            specsStackView.isHidden = false
            
            // Add specs title
            let titleLabel = UILabel()
            titleLabel.text = Constants.Product.specifications
            titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
            titleLabel.textColor = .label
            specsStackView.addArrangedSubview(titleLabel)
            
            // Add each spec
            for spec in specs {
                let specLabel = UILabel()
                specLabel.text = "• \(spec)"
                specLabel.font = .systemFont(ofSize: 14, weight: .regular)
                specLabel.textColor = .secondaryLabel
                specLabel.numberOfLines = 0
                specsStackView.addArrangedSubview(specLabel)
            }
        }
    }
}

