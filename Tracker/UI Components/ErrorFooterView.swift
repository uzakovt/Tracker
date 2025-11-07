import UIKit

class ErrorFooterView: UITableViewHeaderFooterView {
    // MARK: - Variables
    static let reuseIdentifier = "ErrorFooterView"
    let errorLabel = UILabel()
    
    // MARK: - Lifecycle
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupErrorLabel()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupErrorLabel()
    }
    
    // MARK: - Methods
    private func setupErrorLabel() {
        contentView.addSubview(errorLabel)
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.textColor = .red
        errorLabel.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        errorLabel.numberOfLines = 0
        errorLabel.textAlignment = .center
        NSLayoutConstraint.activate([
            errorLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            errorLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
        ])
    }

    func configure(with errorMessage: String?) {
        errorLabel.text = errorMessage
    }
}
