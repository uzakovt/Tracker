import UIKit

final class EmojisGrid: UITableViewCell {
    // MARK: - Variables
    var helper = EmojisGridHelper()
    static let id: String = "EmojisGridHelper"
    private var collectionHeightConstraint: NSLayoutConstraint?
    
    private lazy var emojisGrid: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        collectionView.register(EmojiCellForGrid.self, forCellWithReuseIdentifier: EmojiCellForGrid.id)
        collectionView.allowsMultipleSelection = false
        collectionView.allowsSelection = true
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()
    
    // MARK: - Lifecycle
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        super.invalidateIntrinsicContentSize()
        emojisGrid.dataSource = helper
        emojisGrid.delegate = helper
        contentView.addSubview(emojisGrid)
        
        NSLayoutConstraint.activate([
            emojisGrid.topAnchor.constraint(equalTo: contentView.topAnchor),
            emojisGrid.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            emojisGrid.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            emojisGrid.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class EmojiCellForGrid: UICollectionViewCell {
    // MARK: - Variables
    static let id: String = "EmojiCellForGrid"

    private lazy var emojiLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Lifecycle
    override var isSelected: Bool {
        didSet {
            self.contentView.backgroundColor = isSelected ? .ypLightGray : .clear
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.layer.masksToBounds = true
        self.layer.cornerRadius = 8
        contentView.addSubview(emojiLabel)
        
        NSLayoutConstraint.activate([
            emojiLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Methods
    override func prepareForReuse() {
        contentView.backgroundColor = .clear
    }
    
    func configure(with emoji: String) {
        emojiLabel.text = emoji
    }
}
