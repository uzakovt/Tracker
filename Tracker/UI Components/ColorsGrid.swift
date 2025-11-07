import UIKit

final class ColorsGridCell: UITableViewCell {
    // MARK: - Variables
    var helper = ColorsGridHelper()
    static let id: String = "ColorsGridCell"
    private var collectionHeightConstraint: NSLayoutConstraint?
    
    private lazy var colorsGrid: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        collectionView.register(ColorCellForGrid.self, forCellWithReuseIdentifier: ColorCellForGrid.id)
        collectionView.allowsMultipleSelection = false
        collectionView.allowsSelection = true
        return collectionView
    }()
    
    // MARK: - Lifecycle
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        super.invalidateIntrinsicContentSize()
        colorsGrid.dataSource = helper
        colorsGrid.delegate = helper
        contentView.addSubview(colorsGrid)
        colorsGrid.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            colorsGrid.topAnchor.constraint(equalTo: contentView.topAnchor),
            colorsGrid.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            colorsGrid.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            colorsGrid.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class ColorCellForGrid: UICollectionViewCell {
    // MARK: - Variables
    static let id: String = "ColorCellForGrid"
    private let colorView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()
    
    // MARK: - Lifecycle
    override var isSelected: Bool {
        didSet {
            self.layer.borderWidth = isSelected ? 3 : 0
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.layer.masksToBounds = true
        self.layer.cornerRadius = 8
        contentView.addSubview(colorView)
        
        NSLayoutConstraint.activate([
            colorView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            colorView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            colorView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
            colorView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        colorView.backgroundColor = .clear
    }
    
    // MARK: - Methods
    func setColor(with color: UIColor) {
        self.colorView.backgroundColor = color
        self.layer.borderColor = color.cgColor
    }
}
