import Foundation
import UIKit

final class TrackersController: UIViewController {
    //MARK: - Variables
    var collectionViewHelper: TrackersListCollectionHelper?
    let trackersRecordService = TrackersRecordService.shared
    let trackersService = TrackersListService.shared

    //MARK: - UI Components
    private lazy var trackersCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .white
        cv.alwaysBounceVertical = true
        cv.register(
            TrackerCollectionViewCell.self,
            forCellWithReuseIdentifier: TrackerCollectionViewCell.identifier)
        cv.register(
            CategoryTitleSupplementaryView.self,
            forSupplementaryViewOfKind: UICollectionView
                .elementKindSectionHeader,
            withReuseIdentifier: CategoryTitleSupplementaryView.id)
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    private lazy var emptyListIV: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(resource: .emptyList)
        iv.frame = CGRect(x: 0, y: 0, width: 80, height: 80)
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    private lazy var emptyListLabel: UILabel = {
        let label = UILabel()
        label.text = "Что будем отслеживать?"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 12)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private lazy var stackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.alignment = .center
        sv.spacing = 8
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    private lazy var searchBarView: UISearchBar = {
        let sc = UISearchBar()
        let textField = sc.searchTextField
        sc.placeholder = "Поиск"
        sc.searchBarStyle = .minimal
        sc.layer.cornerRadius = 16
        sc.backgroundColor = .white
        let attributePlaceholder = NSAttributedString(
            string: "Поиск",
            attributes: [
                .foregroundColor: UIColor.gray,
                .font: UIFont.systemFont(ofSize: 17),
            ])
        textField.backgroundColor = .ypLightGray.withAlphaComponent(0.12)
        textField.attributedPlaceholder = attributePlaceholder
        textField.leftView = UIImageView(
            image: UIImage(systemName: "magnifyingglass"))
        textField.leftView?.tintColor = .gray
        textField.clearButtonMode = .whileEditing
        if let clearButton = textField.value(forKey: "clearButton") as? UIButton
        {
            clearButton.setImage(
                UIImage(
                    systemName: "xmark.circle.fill"),
                for: .normal
            )
            clearButton.tintColor = .gray
        }

        return sc
    }()
    private lazy var containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    private lazy var addTrackerButton: UIBarButtonItem = {
        let button = UIBarButtonItem(
            barButtonSystemItem: .add, target: self,
            action: #selector(didTapAddButton))
        button.tintColor = .black
        button.width = 42
        return button
    }()
    private lazy var datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.locale = Locale(identifier: "ru_RU")
        picker.addTarget(
            self, action: #selector(dateValueChanged), for: .valueChanged)
        let label = UILabel()
        label.font = .systemFont(ofSize: 12)
        label.text = CustomDateFormatter.dateFormatter.string(from: picker.date)

        return picker
    }()

    //MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        let helper = TrackersListCollectionHelper()
        helper.view = self
        trackersCollectionView.dataSource = helper
        trackersCollectionView.delegate = helper
        if !helper.reloadData() {
            showEmptyDataPlaceHolder(isFilter: false, state: true)
        } else {
            let foundData = helper.filterCategories(
                with: datePicker.date,
                searchText: searchBarView.searchTextField.text ?? "")
            trackersCollectionView.reloadData()
            showEmptyDataPlaceHolder(isFilter: true, state: foundData)
        }
        self.collectionViewHelper = helper
        searchBarView.delegate = self

    }

    //MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = .white
        navigationItem.setLeftBarButton(addTrackerButton, animated: false)
        navigationItem.setRightBarButton(
            UIBarButtonItem(customView: datePicker), animated: false)

        // Large title stack

        let header = UIStackView()
        header.axis = .vertical
        header.spacing = 8
        header.alignment = .fill
        header.isLayoutMarginsRelativeArrangement = true
        header.layoutMargins = UIEdgeInsets(
            top: 8, left: 8, bottom: 8, right: 8)
        header.translatesAutoresizingMaskIntoConstraints = false

        let largeTitle = UILabel()
        largeTitle.text = "Трекеры"
        largeTitle.font = .systemFont(ofSize: 34, weight: .bold)
        largeTitle.textColor = .black

        header.addArrangedSubview(largeTitle)
        header.addArrangedSubview(searchBarView)

        view.addSubview(containerView)
        containerView.addSubview(header)
        containerView.addSubview(trackersCollectionView)

        //No Data placeholder
        containerView.addSubview(stackView)
        stackView.addArrangedSubview(emptyListIV)
        stackView.addArrangedSubview(emptyListLabel)
        stackView.isHidden = true

        NSLayoutConstraint.activate([

            //ContainerView
            containerView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor),
            containerView.leadingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            containerView.trailingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            containerView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            //Header stackview
            header.topAnchor.constraint(equalTo: containerView.topAnchor),
            header.leadingAnchor.constraint(
                equalTo: containerView.leadingAnchor),
            header.trailingAnchor.constraint(
                equalTo: containerView.trailingAnchor),

            //TrackersCollectionView
            trackersCollectionView.topAnchor.constraint(
                equalTo: header.bottomAnchor, constant: 8),
            trackersCollectionView.leadingAnchor.constraint(
                equalTo: containerView.leadingAnchor),
            trackersCollectionView.trailingAnchor.constraint(
                equalTo: containerView.trailingAnchor),
            trackersCollectionView.bottomAnchor.constraint(
                equalTo: containerView.bottomAnchor),

            //No Data placeholder
            stackView.centerXAnchor.constraint(
                equalTo: containerView.safeAreaLayoutGuide.centerXAnchor),
            stackView.centerYAnchor.constraint(
                equalTo: containerView.safeAreaLayoutGuide.centerYAnchor),

        ])

    }

    //MARK: - Actions
    @objc private func dateValueChanged(_ sender: UIDatePicker) {
        getCurrentFileteredData(
            search: searchBarView.text, date: datePicker.date)

    }

    @objc private func didTapAddButton() {
        let addTrackerVC = AddTrackerViewController()
        addTrackerVC.modalPresentationStyle = .pageSheet
        addTrackerVC.isModalInPresentation = true
        addTrackerVC.delegate = self
        present(addTrackerVC, animated: true)
    }

    //MARK: - Methods
    private func getCurrentFileteredData(search: String?, date: Date) {
        guard
            let foundTrackers = collectionViewHelper?.filterCategories(
                with: date,
                searchText: search ?? ""
            )
        else { return }
        trackersCollectionView.reloadData()
        showEmptyDataPlaceHolder(isFilter: true, state: foundTrackers)

    }
    private func showEmptyDataPlaceHolder(isFilter: Bool, state: Bool) {
        emptyListIV.image =
            isFilter
            ? UIImage(resource: .noDataFound) : UIImage(resource: .emptyList)
        emptyListLabel.text =
            isFilter ? "Ничего не найдено" : "Что будем отслеживать?"

        stackView.isHidden = state
    }
}

//MARK: - UISearchBarDelegate
extension TrackersController: UISearchBarDelegate {

    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBarView.setShowsCancelButton(true, animated: true)
    }
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBarView.setShowsCancelButton(false, animated: true)
        getCurrentFileteredData(search: searchBar.text, date: datePicker.date)
    }
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBarView.setShowsCancelButton(false, animated: true)
        searchBarView.resignFirstResponder()
        getCurrentFileteredData(search: searchBar.text, date: datePicker.date)
    }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBarView.resignFirstResponder()
        getCurrentFileteredData(search: searchBar.text, date: datePicker.date)
    }
}

//MARK: - AddTrackerControllerDelegate
extension TrackersController: AddTrackerControllerDelegate {
    func didCreateTracker(tracker: TrackerCategory) {
        trackersService.addTrackerInCategory(trackerCategory: tracker)
        _ = collectionViewHelper?.reloadData()
        _ = collectionViewHelper?.filterCategories(
            with: datePicker.date, searchText: searchBarView.text ?? "")
        trackersCollectionView.reloadData()
    }
}

//MARK: - TrackerCellDelegate
extension TrackersController: TrackerCellDelegate {
    func changeTrackerCompletionState(
        for tracker: UUID, to state: Bool, indexPath: IndexPath
    ) {
        let record = TrackerRecord(
            trackerId: tracker, date: datePicker.date)
        trackersRecordService.changeCompletionState(for: record, state: state)
        trackersCollectionView.reloadItems(at: [indexPath])
    }
}

//MARK: - TrackersControllerProtocol
extension TrackersController: TrackersControllerProtocol {
    func getSelectedDate() -> Date {
        return datePicker.date
    }

    func checkIfTrackerCompletedOnDate(for trackerId: UUID) -> Bool {
        let isCompleted = trackersRecordService.completedTrackers.contains {
            record in
            let isSameDate = Calendar.current.isDate(
                record.date, inSameDayAs: datePicker.date)
            return record.trackerId == trackerId && isSameDate
        }
        return isCompleted
    }
}
