//
//  ProductListViewModel.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//  ViewModel for Product List
//

import Foundation

enum ViewState {
    case idle
    case loading
    case success
    case error(Error)
    case empty
}

final class ProductListViewModel {
    // MARK: - Properties
    private let fetchProductsUseCase: FetchProductsUseCaseProtocol
    private(set) var products: [Product] = []
    private(set) var currentPage = 0
    private(set) var isLoading = false
    private(set) var hasMorePages = true
    private var totalPages = 0
    
    // MARK: - Bindings
    var onStateChanged: ((ViewState) -> Void)?
    var onProductsUpdated: (([Product]) -> Void)?
    var onPaginationLoading: ((Bool) -> Void)?
    
    // MARK: - Initialization
    init(fetchProductsUseCase: FetchProductsUseCaseProtocol) {
        self.fetchProductsUseCase = fetchProductsUseCase
    }
    
    // MARK: - Public Methods
    func loadProducts(refresh: Bool = false) {
        guard !isLoading else { return }
        
        if refresh {
            currentPage = 0
            products = []
            hasMorePages = true
        }
        
        isLoading = true
        onStateChanged?(.loading)
        
        Task { @MainActor in
            do {
                let result = try await fetchProductsUseCase.execute(
                    page: currentPage,
                    limit: Constants.API.defaultLimit,
                    category: Constants.API.defaultCategory
                )
                
                if refresh {
                    products = result.products
                } else {
                    products.append(contentsOf: result.products)
                }
                
                hasMorePages = result.pagination.hasMorePages
                totalPages = result.pagination.totalPages
                currentPage += 1
                
                isLoading = false
                
                if products.isEmpty {
                    onStateChanged?(.empty)
                } else {
                    onStateChanged?(.success)
                    onProductsUpdated?(products)
                }
            } catch {
                isLoading = false
                onStateChanged?(.error(error))
            }
        }
    }
    
    func loadNextPage() {
        guard !isLoading, hasMorePages else { return }
        
        isLoading = true
        onPaginationLoading?(true)
        
        Task { @MainActor in
            do {
                let result = try await fetchProductsUseCase.execute(
                    page: currentPage,
                    limit: Constants.API.defaultLimit,
                    category: Constants.API.defaultCategory
                )
                
                products.append(contentsOf: result.products)
                hasMorePages = result.pagination.hasMorePages
                totalPages = result.pagination.totalPages
                currentPage += 1
                
                isLoading = false
                onPaginationLoading?(false)
                onProductsUpdated?(products)
            } catch {
                isLoading = false
                onPaginationLoading?(false)
                // Silent fail for pagination errors
                print("Pagination error: \(error.localizedDescription)")
            }
        }
    }
    
    func numberOfProducts() -> Int {
        return products.count
    }
    
    func product(at index: Int) -> Product? {
        guard index >= 0 && index < products.count else { return nil }
        return products[index]
    }
    
    func shouldLoadMore(at index: Int) -> Bool {
        return index >= products.count - Constants.UI.paginationThreshold && hasMorePages && !isLoading
    }
}

