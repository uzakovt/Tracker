import UIKit

class ErrorFooterView: UITableViewHeaderFooterView {
    static let reuseIdentifier = "ErrorFooterView"
    let errorLabel = UILabel()

    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupErrorLabel()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupErrorLabel()
    }

    private func setupErrorLabel() {
        contentView.addSubview(errorLabel)
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.textColor = .red // Or any other error color
        errorLabel.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        errorLabel.numberOfLines = 0 // Allow multiple lines for error messages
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
