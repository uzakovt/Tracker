import UIKit

final class TrackerScheduleViewController: UIViewController {
    
    //MARK: - Variables
    private let days = WeekDays.allCases
    private var selected: [WeekDays]
    var onDone: (([WeekDays]) -> Void)?
    
    //MARK: - UI Components
    private lazy var doneButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Готово", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        button.backgroundColor = .label
        button.tintColor = .systemBackground
        button.layer.cornerRadius = 16
        button.addTarget(
            self, action: #selector(doneTapped), for: .touchUpInside)
        return button
    }()
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(ScheduleDayCell.self, forCellReuseIdentifier: "cell")
        tableView.backgroundColor = .systemBackground
        tableView.separatorColor = .gray
        tableView.separatorInset = UIEdgeInsets(
            top: 0, left: 16, bottom: 0, right: 16)
        tableView.separatorStyle = .singleLine
        tableView.layer.masksToBounds = true
        tableView.layer.cornerRadius = 16
        return tableView
    }()
    private lazy var titleLabel: UILabel = {
        let title = UILabel()
        title.font = .systemFont(ofSize: 16, weight: .medium)
        title.text = "Расписание"
        title.textAlignment = .center
        title.translatesAutoresizingMaskIntoConstraints = false
        return title
    }()

    //MARK: - Lifecycle
    init(initialSelection: [WeekDays]) {
        self.selected = initialSelection
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        setupUI()
    }
    
    //MARK: - Setup UI
    private func setupUI() {

        view.backgroundColor = .systemBackground
        view.addSubview(titleLabel)
        view.addSubview(tableView)
        view.addSubview(doneButton)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(
                equalTo: view.topAnchor, constant: 24),
            doneButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 60),

            tableView.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(
                equalTo: doneButton.topAnchor, constant: -12),
        ])
    }
    
    //MARK: - Methods
    @objc private func doneTapped() {
        onDone?(selected.sorted {weekday1, weekday2 in
            weekday1.rawValue < weekday2.rawValue
        })
        dismiss(animated: true)
    }

    @objc private func switchChanged(_ sender: UISwitch) {
        guard let day = WeekDays(rawValue: sender.tag) else { return }
        if sender.isOn {
            selected.append(day)
        } else {
            selected.removeAll { wday in
                wday == day

            }
        }
    }
}

//MARK: - UITableViewDataSource, UITableViewDelegate
extension TrackerScheduleViewController: UITableViewDataSource,
    UITableViewDelegate
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    { days.count }
    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        guard
            let cell = tableView.dequeueReusableCell(
                withIdentifier: "cell", for: indexPath) as? ScheduleDayCell
        else { return UITableViewCell() }
        let day = days[indexPath.row]
        cell.titleLabel.text = day.title
        cell.toggle.tag = day.rawValue
        cell.toggle.isOn = selected.contains(day)
        cell.toggle.removeTarget(nil, action: nil, for: .allEvents)
        cell.toggle.addTarget(
            self, action: #selector(switchChanged(_:)), for: .valueChanged)
        return cell
    }
    func tableView(
        _ tableView: UITableView, heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        return 75
    }
}
