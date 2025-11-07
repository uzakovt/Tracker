import UIKit

final class AddTrackerViewController: UIViewController {

    //MARK: - Variables
    enum Section: Int, CaseIterable { case name, pickers, emojis, colors }
    enum PickerRow: Int, CaseIterable { case category, schedule }
    
    var presenter: AddTrackerPresenter?
    var helper: AddTrackerTableViewHelper?
    private let basicCellId = "BasicCell"



    //MARK: - UI Components
    private lazy var createButton: UIButton = {
        let button = AddTrackerButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Создать", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 16
        button.clipsToBounds = true
        button.isEnabled = false
        button.addTarget(
            self,
            action: #selector(createTapped),
            for: .touchUpInside
        )
        return button
    }()

    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Отменить", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = .systemBackground
        button.tintColor = .red
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.red.cgColor
        button.layer.cornerRadius = 16
        button.addTarget(
            self,
            action: #selector(cancelTapped),
            for: .touchUpInside
        )
        return button
    }()
    private lazy var buttonStackView: UIStackView = {
        let buttonStackView = UIStackView(arrangedSubviews: [
            cancelButton, createButton,
        ])
        buttonStackView.axis = .horizontal
        buttonStackView.distribution = .fillEqually
        buttonStackView.spacing = 8
        buttonStackView.alignment = .fill
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        return buttonStackView
    }()

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(
            TextFieldCell.self,
            forCellReuseIdentifier: TextFieldCell.id
        )
        tableView.register(
            UITableViewCell.self,
            forCellReuseIdentifier: basicCellId
        )
        tableView.register(
            ErrorFooterView.self,
            forHeaderFooterViewReuseIdentifier: ErrorFooterView.reuseIdentifier
        )
        tableView.register(
            TableViewHeaderView.self,
            forHeaderFooterViewReuseIdentifier: TableViewHeaderView.id
        )
        tableView.register(
            ColorsGridCell.self,
            forCellReuseIdentifier: ColorsGridCell.id
        )
        tableView.register(
            EmojisGrid.self,
            forCellReuseIdentifier: EmojisGrid.id
        )
        tableView.keyboardDismissMode = .onDrag
        tableView.backgroundColor = .systemBackground
        tableView.layer.masksToBounds = true
        tableView.layer.cornerRadius = 16
        tableView.separatorStyle = .singleLine
        tableView.separatorInset = UIEdgeInsets(
            top: 0,
            left: 16,
            bottom: 0,
            right: 16
        )
        tableView.alwaysBounceVertical = true
        tableView.separatorColor = .gray
        return tableView
    }()
    lazy var titleLabel: UILabel = {
        let title = UILabel()
        title.font = .systemFont(ofSize: 16, weight: .medium)
        title.text = "Новая привычка"
        title.textAlignment = .center
        title.translatesAutoresizingMaskIntoConstraints = false
        return title
    }()
    lazy var textFieldErrorLabel: UILabel = {
        let title = UILabel()
        title.font = .systemFont(ofSize: 17, weight: .regular)
        title.text = "Ограничение 38 символов"
        title.textColor = .red
        title.textAlignment = .center
        title.translatesAutoresizingMaskIntoConstraints = false
        return title
    }()

    //MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        let presenter = AddTrackerPresenter()
        presenter.delegate = self
        self.presenter = presenter
        let helper = AddTrackerTableViewHelper()
        helper.presenter = presenter
        self.helper = helper
        tableView.dataSource = helper
        tableView.delegate = helper
        setupUI()

    }

    //MARK: - setupUI
    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(titleLabel)
        view.addSubview(tableView)
        view.addSubview(buttonStackView)
        view.addSubview(textFieldErrorLabel)
        textFieldErrorLabel.isHidden = true

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(
                equalTo: view.topAnchor,
                constant: 24
            ),

            tableView.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 16
            ),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(
                equalTo: buttonStackView.topAnchor,
                constant: -16
            ),
            buttonStackView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),
            buttonStackView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),
            buttonStackView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -16
            ),
            buttonStackView.heightAnchor.constraint(equalToConstant: 60),
        ])
    }

    //MARK: - objc Methods
    @objc func createTapped() {
        presenter?.createTracker()
        dismiss(animated: true)
    }
    @objc func cancelTapped() {
        presenter?.trackerCanceled()
        dismiss(animated: true)
    }

    //MARK: - Methods

}

// MARK: - AddTrackerPresenterDelegate
extension AddTrackerViewController: AddTrackerPresenterDelegate {
    func changeAddButtonState(state: Bool) {
        createButton.isEnabled = state
    }
    func presentAsSheet(_ vc: UIViewController) {
        vc.modalPresentationStyle = .formSheet
        present(vc, animated: true)
    }
    
    func reloadRows(at indexPaths: [IndexPath], animation: UITableView.RowAnimation) {
        tableView.reloadRows(at: indexPaths, with: animation)
    }
    
    func changeTitleErrorState(isHidden state: Bool) {
        tableView.performBatchUpdates({
            tableView.sectionFooterHeight = state ? 0 : 24
        })
    }
}
