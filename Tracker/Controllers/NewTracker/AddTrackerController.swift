import UIKit

protocol AddTrackerControllerDelegate: AnyObject {
    func didCreateTracker(tracker: TrackerCategory)
}

final class AddTrackerViewController: UIViewController {

    //MARK: - Variables
    enum Section: Int, CaseIterable { case name, pickers }
    enum PickerRow: Int, CaseIterable { case category, schedule }

    weak var delegate: AddTrackerControllerDelegate?
    private let trackersService = TrackersListService.shared
    private let textFieldCellId = "TextFieldCell"
    private let basicCellId = "BasicCell"
    var tracker: Tracker?

    private var selectedDays: [WeekDays] = [] {
        didSet {
            createButton.isEnabled = checkIfCanBeCreated(
                title: trackerTitle, days: selectedDays)
        }
    }
    var trackerTitle: String = "" {
        didSet {
            createButton.isEnabled = checkIfCanBeCreated(
                title: trackerTitle, days: selectedDays)
        }
    }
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
            self, action: #selector(createTapped), for: .touchUpInside)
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
            self, action: #selector(cancelTapped), for: .touchUpInside)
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
            TextFieldCell.self, forCellReuseIdentifier: textFieldCellId)
        tableView.register(
            UITableViewCell.self, forCellReuseIdentifier: basicCellId)
        tableView.register(
            ErrorFooterView.self,
            forHeaderFooterViewReuseIdentifier: ErrorFooterView.reuseIdentifier)
        tableView.keyboardDismissMode = .onDrag
        tableView.backgroundColor = .systemBackground
        tableView.layer.masksToBounds = true
        tableView.layer.cornerRadius = 16
        tableView.separatorStyle = .singleLine
        tableView.separatorInset = UIEdgeInsets(
            top: 0, left: 16, bottom: 0, right: 16)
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
        tableView.dataSource = self
        tableView.delegate = self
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
                equalTo: view.topAnchor, constant: 24),

            tableView.topAnchor.constraint(
                equalTo: titleLabel.topAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(
                equalTo: buttonStackView.topAnchor, constant: -16),
            buttonStackView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor, constant: 20),
            buttonStackView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor, constant: -20),
            buttonStackView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            buttonStackView.heightAnchor.constraint(equalToConstant: 60),
        ])
    }

    //MARK: - objc Methods
    @objc func createTapped() {
        let tracker = Tracker(
            id: UUID(), title: trackerTitle, color: .cyan, emoji: "🙂",
            schedule: selectedDays)
        let category = TrackerCategory(
            title: "Важное но заглушка", trackers: [tracker])
        delegate?.didCreateTracker(tracker: category)
        dismiss(animated: true)
    }
    @objc func cancelTapped() {
        trackerTitle = ""
        selectedDays = []
        dismiss(animated: true)
    }
    private func checkIfCanBeCreated(title: String, days: [WeekDays]) -> Bool {
        if !title.isEmpty && !days.isEmpty {
            return true
        } else {
            return false
        }
    }

    //MARK: - Methods
    private func scheduleSummary() -> String? {
        guard !selectedDays.isEmpty else { return nil }
        if selectedDays.count == 7 { return "Каждый день" }
        return selectedDays.map { day in day.short }.joined(separator: ", ")
    }

    private func presentAsSheet(_ vc: UIViewController) {
        vc.modalPresentationStyle = .formSheet
        present(vc, animated: true)
    }
}

//MARK: - UITableViewDataSource, UITableViewDelegate
extension AddTrackerViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        switch Section(rawValue: section)! {
        case .name: return 1
        case .pickers: return 2
        }
    }

    func tableView(
        _ tableView: UITableView, viewForFooterInSection section: Int
    ) -> UIView? {
        if Section(rawValue: section) == .name {
            guard
                let footer = tableView.dequeueReusableHeaderFooterView(
                    withIdentifier: ErrorFooterView.reuseIdentifier)
                    as? ErrorFooterView
            else { return UITableViewHeaderFooterView() }
            footer.configure(with: "Ограничение 38 символов")
            return footer
        }
        return UITableViewHeaderFooterView()
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        switch Section(rawValue: indexPath.section)! {
        case .name:
            guard
                let cell = tableView.dequeueReusableCell(
                    withIdentifier: textFieldCellId, for: indexPath)
                    as? TextFieldCell
            else { return UITableViewCell() }
            cell.delegate = self
            return cell

        case .pickers:
            let cell = tableView.dequeueReusableCell(
                withIdentifier: basicCellId, for: indexPath)
            cell.accessoryType = .disclosureIndicator
            cell.backgroundColor = .ypLightGray.withAlphaComponent(0.3)

            var content = cell.defaultContentConfiguration()
            content.textProperties.font = .systemFont(ofSize: 17)
            content.textProperties.color = .black
            content.secondaryTextProperties.color = .gray
            content.secondaryTextProperties.font = .systemFont(ofSize: 17)

            if indexPath.row == PickerRow.category.rawValue {
                content.text = "Категория"
                content.secondaryText = "Важное"
            } else {
                content.text = "Расписание"
                content.secondaryText = scheduleSummary()
            }
            cell.contentConfiguration = content
            return cell
        }
    }

    func tableView(
        _ tableView: UITableView, didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard Section(rawValue: indexPath.section) == .pickers else { return }

        if indexPath.row == PickerRow.schedule.rawValue {
            let vc = TrackerScheduleViewController(
                initialSelection: selectedDays)
            vc.onDone = { [weak self] days in
                self?.selectedDays = days
                self?.tableView.reloadRows(at: [indexPath], with: .automatic)
            }
            presentAsSheet(vc)
        }
    }

    func tableView(
        _ tableView: UITableView, heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        return 75
    }

    func tableView(
        _ tableView: UITableView, heightForFooterInSection section: Int
    ) -> CGFloat { 0 }
}

//MARK: - TextFieldCellDelegate
extension AddTrackerViewController: TextFieldCellDelegate {
    func setTrackerTitle(_ title: String) {
        trackerTitle = title
    }
    func changeIncreasedLimitErrorState(for state: Bool) {
        tableView.performBatchUpdates({
            tableView.sectionFooterHeight = state ? 0 : 24
        })
    }
}
