//
//  Constants.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//  App Constants
//

import Foundation

enum Constants {
    enum API {
        static let baseURL = "https://fakeapi.net"
        static let defaultCategory = "electronics"
        static let defaultLimit = 10
    }
    
    // MARK: - UI
    enum UI {
        static let paginationThreshold = 3
        static let cornerRadius: CGFloat = 8.0
        static let defaultPadding: CGFloat = 16.0
    }
    
    // MARK: - Images
    enum Images {
        static let placeholder = "photo"
    }
    
    // MARK: - Navigation Titles
    enum Navigation {
        static let productsTitle = "Products"
        static let productDetailsTitle = "Product Details"
    }

    // MARK: - Loading
    enum Loading {
        static let productsLoading = "Loading products..."
        static let genericLoading = "Loading..."
    }

    // MARK: - Empty State
    enum EmptyState {
        static let noProductsTitle = "No Products Available"
        static let noProductsMessage = "There are no products to display at the moment."
    }

    // MARK: - Error
    enum Error {
        static let genericTitle = "Error"
        static let noInternetTitle = "No Internet Connection"
        static let noInternetMessage = "Please check your network settings and try again."
        static let serverErrorTitle = "Server Error"
        static let dataErrorTitle = "Data Error"
        static let somethingWentWrong = "Something Went Wrong"
        static let tryAgainLater = "Please try again later."
        static let unableToConnect = "Unable to connect to the server. Please try again later."
        static let unableToProcess = "Unable to process the data. Please try again."
    }

    // MARK: - Buttons
    enum Buttons {
        static let retry = "Retry"
        static let ok = "OK"
    }

    // MARK: - Product
    enum Product {
        static let specifications = "Specifications"
        static let yes = "Yes"
        static let no = "No"
        static let showProductDetail = "ShowProductDetail"
    }
}

