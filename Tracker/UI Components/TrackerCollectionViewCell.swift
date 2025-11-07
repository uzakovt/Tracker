import UIKit

final class TrackerCollectionViewCell: UICollectionViewCell {
    //MARK: - Variables
    static let identifier = "TrackerCollectionViewCell"
    weak var delegate: TrackerCellDelegate?
    private var isCompletedToday: Bool = false
    var id: UUID?
    private var indexPath: IndexPath?

    private lazy var cardView: UIView = {
        let cardView = UIView()
        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.layer.cornerRadius = 16
        cardView.layer.masksToBounds = true
        return cardView
    }()
    private lazy var emojiWrap: UIView = {
        let emojiWrap = UIView()
        emojiWrap.translatesAutoresizingMaskIntoConstraints = false
        emojiWrap.layer.cornerRadius = 18
        emojiWrap.backgroundColor = .white.withAlphaComponent(0.3)
        return emojiWrap
    }()
    private lazy var emojiLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 18)
        return label
    }()
    private lazy var titleLabel: UILabel = {
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        return titleLabel
    }()
    private lazy var daysLabel: UILabel = {
        let daysLabel = UILabel()
        daysLabel.translatesAutoresizingMaskIntoConstraints = false
        daysLabel.font = .systemFont(ofSize: 12, weight: .medium)
        daysLabel.textColor = .label
        return daysLabel
    }()
    private lazy var plusButton: UIButton = {
        let button = UIButton()
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tintColor = .white
        button.layer.cornerRadius = 17
        button.backgroundColor = .systemGreen
        button.addTarget(self, action: #selector(tapPlus), for: .touchUpInside)
        return button
    }()
    
    //MARK: - Lifecycle
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    required init?(coder: NSCoder) { fatalError() }
    
    //MARK: - Setup UI
    private func setupUI() {
        contentView.backgroundColor = .clear
        contentView.addSubview(cardView)
        emojiWrap.addSubview(emojiLabel)
        cardView.addSubview(emojiWrap)
        cardView.addSubview(titleLabel)

        let bottomStack = UIStackView(arrangedSubviews: [daysLabel, plusButton])
        bottomStack.axis = .horizontal
        bottomStack.spacing = 8
        bottomStack.alignment = .center
        bottomStack.distribution = .equalSpacing
        bottomStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(bottomStack)

        // Layout
        NSLayoutConstraint.activate([
            //cardview
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(
                equalTo: bottomStack.topAnchor, constant: -8),
            
            //emoji Wrap
            emojiWrap.topAnchor.constraint(
                equalTo: cardView.topAnchor, constant: 12),
            emojiWrap.leadingAnchor.constraint(
                equalTo: cardView.leadingAnchor, constant: 12),
            emojiWrap.widthAnchor.constraint(equalToConstant: 34),
            emojiWrap.heightAnchor.constraint(equalToConstant: 34),
            
            //emoji Label
            emojiLabel.centerXAnchor.constraint(
                equalTo: emojiWrap.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(
                equalTo: emojiWrap.centerYAnchor),
            
            //title Label
            titleLabel.leadingAnchor.constraint(
                equalTo: cardView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(
                equalTo: cardView.trailingAnchor, constant: -16),
            titleLabel.bottomAnchor.constraint(
                equalTo: cardView.bottomAnchor, constant: -12),

            //bottom stack
            bottomStack.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor, constant: 12),
            bottomStack.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor, constant: -12),
            bottomStack.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor),
            
            //plusbutton
            plusButton.widthAnchor.constraint(equalToConstant: 35),
            plusButton.heightAnchor.constraint(equalToConstant: 35),
        ])
    }
    
    //MARK: - Methods
    func configure(
        with tracker: Tracker, isCompletedToday: Bool, indexPath: IndexPath,
        completedDays: Int, selectedDate: Date
    ) {
        self.isCompletedToday = isCompletedToday
        self.id = tracker.id
        self.indexPath = indexPath
        plusButton.setImage(
            self.isCompletedToday
                ? UIImage(systemName: "checkmark")
                : UIImage(systemName: "plus"), for: .normal)
        plusButton.isEnabled =
            Calendar.current.isDate(Date(), inSameDayAs: selectedDate)
            || selectedDate < Date()
        titleLabel.text = tracker.title
        emojiLabel.text = tracker.emoji
        cardView.backgroundColor = tracker.color
        plusButton.backgroundColor = tracker.color
        daysLabel.text = "\(completedDays) День"
    }

    @objc private func tapPlus() {
        guard let id = self.id,
            let indexPath = self.indexPath
        else {
            assertionFailure("No tracker id for cell")
            return
        }
        delegate?.changeTrackerCompletionState(
            for: id, to: !isCompletedToday, indexPath: indexPath)
    }
}
