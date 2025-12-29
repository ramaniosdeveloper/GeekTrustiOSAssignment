//
//  ProductListViewController.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//  Product List View Controller
//

import UIKit

final class ProductListViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    
    // MARK: - Properties
    private var viewModel: ProductListViewModel!
    private var loadingView: LoadingView?
    private var errorView: ErrorView?
    private var emptyStateView: EmptyStateView?
    private lazy var refreshControl: UIRefreshControl = {
        let control = UIRefreshControl()
        control.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        return control
    }()
    
    private let footerLoadingView: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewModel()
        setupUI()
        setupTableView()
        bindViewModel()
        viewModel.loadProducts()
    }
    
    // MARK: - Setup
    private func setupViewModel() {
        let networkService = NetworkService()
        let repository = ProductRepository(networkService: networkService)
        let useCase = FetchProductsUseCase(repository: repository)
        viewModel = ProductListViewModel(fetchProductsUseCase: useCase)
    }
    
    private func setupUI() {
        title = Constants.Navigation.productsTitle
        navigationController?.navigationBar.prefersLargeTitles = true
        view.backgroundColor = .systemBackground
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.refreshControl = refreshControl
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
        tableView.separatorStyle = .singleLine
        tableView.tableFooterView = footerLoadingView
    }
    
    private func bindViewModel() {
        viewModel.onStateChanged = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onProductsUpdated = { [weak self] _ in
            self?.tableView.reloadData()
        }
        
        viewModel.onPaginationLoading = { [weak self] isLoading in
            if isLoading {
                self?.footerLoadingView.startAnimating()
            } else {
                self?.footerLoadingView.stopAnimating()
            }
        }
    }
    
    // MARK: - State Handling
    private func handleStateChange(_ state: ViewState) {
        hideAllStateViews()
        refreshControl.endRefreshing()
        
        switch state {
        case .idle:
            break
            
        case .loading:
            if viewModel.numberOfProducts() == 0 {
                showLoadingView()
            }
            
        case .success:
            tableView.isHidden = false
            
        case .error(let error):
            if viewModel.numberOfProducts() == 0 {
                showErrorView(error: error)
            } else {
                showErrorAlert(error: error)
            }
            
        case .empty:
            showEmptyStateView()
        }
    }
    
    private func showLoadingView() {
        tableView.isHidden = true
        loadingView = LoadingView(message: Constants.Loading.productsLoading)
        loadingView?.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loadingView!)
        
        NSLayoutConstraint.activate([
            loadingView!.topAnchor.constraint(equalTo: view.topAnchor),
            loadingView!.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingView!.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingView!.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func showErrorView(error: Error) {
        tableView.isHidden = true
        errorView = ErrorView(error: error)
        errorView?.translatesAutoresizingMaskIntoConstraints = false
        errorView?.onRetryTapped = { [weak self] in
            self?.viewModel.loadProducts(refresh: true)
        }
        view.addSubview(errorView!)
        
        NSLayoutConstraint.activate([
            errorView!.topAnchor.constraint(equalTo: view.topAnchor),
            errorView!.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorView!.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            errorView!.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func showEmptyStateView() {
        tableView.isHidden = true
        emptyStateView = EmptyStateView()
        emptyStateView?.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateView!)
        
        NSLayoutConstraint.activate([
            emptyStateView!.topAnchor.constraint(equalTo: view.topAnchor),
            emptyStateView!.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView!.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyStateView!.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func showErrorAlert(error: Error) {
        let alert = UIAlertController(
            title: "Error",
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: Constants.Buttons.ok, style: .default))
        present(alert, animated: true)
    }
    
    private func hideAllStateViews() {
        loadingView?.removeFromSuperview()
        errorView?.removeFromSuperview()
        emptyStateView?.removeFromSuperview()
        loadingView = nil
        errorView = nil
        emptyStateView = nil
    }
    
    // MARK: - Actions
    @objc private func handleRefresh() {
        viewModel.loadProducts(refresh: true)
    }
    
    // MARK: - Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == Constants.Product.showProductDetail,
           let detailVC = segue.destination as? ProductDetailViewController,
           let product = sender as? Product {
            detailVC.viewModel = ProductDetailViewModel(product: product)
        }
    }
}

// MARK: - UITableViewDataSource
extension ProductListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numberOfProducts()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.reuseIdentifier, for: indexPath) as? ProductTableViewCell,
              let product = viewModel.product(at: indexPath.row) else {
            return UITableViewCell()
        }
        
        cell.configure(with: product)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ProductListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let product = viewModel.product(at: indexPath.row) else { return }
        performSegue(withIdentifier: Constants.Product.showProductDetail, sender: product)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if viewModel.shouldLoadMore(at: indexPath.row) {
            viewModel.loadNextPage()
        }
    }
}

