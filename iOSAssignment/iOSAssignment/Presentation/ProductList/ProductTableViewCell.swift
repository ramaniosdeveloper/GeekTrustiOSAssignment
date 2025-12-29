//
//  ProductTableViewCell.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//  Custom TableView Cell for Product
//

import UIKit

final class ProductTableViewCell: UITableViewCell {
    static let reuseIdentifier = "ProductCell"
    
    // MARK: - IBOutlets
    @IBOutlet weak var productImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    
    // MARK: - Lifecycle
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        productImageView.cancelImageLoad()
        productImageView.image = nil
        titleLabel.text = nil
        descriptionLabel.text = nil
        categoryLabel.text = nil
        priceLabel.text = nil
    }
    
    // MARK: - Setup
    private func setupUI() {
        productImageView.layer.cornerRadius = Constants.UI.cornerRadius
        productImageView.clipsToBounds = true
        productImageView.contentMode = .scaleAspectFill
        
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .label
        
        descriptionLabel.font = .systemFont(ofSize: 14, weight: .regular)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 2
        
        categoryLabel.font = .systemFont(ofSize: 12, weight: .medium)
        categoryLabel.textColor = .systemBlue
        
        priceLabel.font = .systemFont(ofSize: 16, weight: .bold)
        priceLabel.textColor = .systemGreen
    }
    
    // MARK: - Configuration
    func configure(with product: Product) {
        titleLabel.text = product.title
        descriptionLabel.text = product.description
        categoryLabel.text = product.category.uppercased()
        priceLabel.text = String(format: "$%.2f", product.price)
        let placeholder = UIImage(systemName: Constants.Images.placeholder)
        productImageView.loadImage(from: product.image, placeholder: placeholder)
    }
}

