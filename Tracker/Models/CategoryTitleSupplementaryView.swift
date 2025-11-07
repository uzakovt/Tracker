import UIKit

final class CategoryTitleSupplementaryView: UICollectionReusableView {
    static let id = "categoryHeader"
    
    //MARK: - UI Components
    private lazy var titleLabel: UILabel = {
        let title = UILabel()
        title.textColor = .black
        title.numberOfLines = 0
        title.font = .systemFont(ofSize: 19, weight: .bold)
        title.textAlignment = .left
        title.translatesAutoresizingMaskIntoConstraints = false
        return title
    }()
    
    //MARK: - Lifecycle
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(titleLabel)
        titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 28).isActive = true
    }
    
    //MARK: - Methods
    func configure(with title: String) {
        titleLabel.text = title
    }
}
