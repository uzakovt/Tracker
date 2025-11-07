import UIKit

protocol AddTrackerControllerProtocol: AnyObject {
    func presentScheduleVC(indexPath: IndexPath)
    func scheduleSummary() -> String?
}

final class AddTrackerTableViewHelper: NSObject, UITableViewDataSource,
    UITableViewDelegate
{
    //  MARK: - Variables
    enum Section: Int, CaseIterable { case name, pickers, emojis, colors }
    enum PickerRow: Int, CaseIterable { case category, schedule }
    private let textFieldCellId = "TextFieldCell"
    private let basicCellId = "BasicCell"
    weak var presenter: AddTrackerControllerProtocol?

    // MARK: - UITableViewDataSource, UITableViewDelegate Methods
    func numberOfSections(in tableView: UITableView) -> Int {
        AddTrackerViewController.Section.allCases.count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        switch AddTrackerViewController.Section(rawValue: section)! {
        case .name:
            return 1
        case .pickers:
            return 2
        case .colors:
            return 1
        case .emojis:
            return 1
        }
    }

    func tableView(
        _ tableView: UITableView,
        viewForFooterInSection section: Int
    ) -> UIView? {
        if AddTrackerViewController.Section(rawValue: section) == .name {
            guard
                let footer = tableView.dequeueReusableHeaderFooterView(
                    withIdentifier: ErrorFooterView.reuseIdentifier
                )
                    as? ErrorFooterView
            else { return UITableViewHeaderFooterView() }
            footer.configure(with: "Ограничение 38 символов")
            return footer
        }
        return UITableViewHeaderFooterView()
    }
    func tableView(
        _ tableView: UITableView,
        viewForHeaderInSection section: Int
    ) -> UIView? {
        guard let sec = AddTrackerViewController.Section(rawValue: section)
        else {
            return nil
        }
        guard sec == .colors || sec == .emojis else {
            return nil
        }
        guard
            let header = tableView.dequeueReusableHeaderFooterView(
                withIdentifier: TableViewHeaderView.id
            ) as? TableViewHeaderView
        else {
            return UITableViewHeaderFooterView()
        }
        header.configure(with: sec == .colors ? "Цвет" : "Emoji")
        return header
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        switch AddTrackerViewController.Section(rawValue: indexPath.section)! {
        case .name:
            guard
                let cell = tableView.dequeueReusableCell(
                    withIdentifier: textFieldCellId,
                    for: indexPath
                )
                    as? TextFieldCell
            else { return UITableViewCell() }
            cell.delegate = self.presenter as? TextFieldCellDelegate
            return cell

        case .pickers:
            let cell = tableView.dequeueReusableCell(
                withIdentifier: basicCellId,
                for: indexPath
            )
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
                content.secondaryText = presenter?.scheduleSummary()
            }
            cell.contentConfiguration = content
            return cell
        case .emojis:
            let cell =
                tableView.dequeueReusableCell(
                    withIdentifier: EmojisGrid.id,
                    for: indexPath
                ) as? EmojisGrid ?? EmojisGrid()
            cell.helper.delegate = self.presenter as? EmojisGridDelegate
            return cell
        case .colors:
            let cell =
                tableView.dequeueReusableCell(
                    withIdentifier: ColorsGridCell.id,
                    for: indexPath
                ) as? ColorsGridCell ?? ColorsGridCell()
            cell.helper.delegate = self.presenter as? ColorsGridDelegate
            return cell
        }
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard
            AddTrackerViewController.Section(rawValue: indexPath.section)
                == .pickers
        else { return }

        if indexPath.row == PickerRow.schedule.rawValue {
            presenter?.presentScheduleVC(indexPath: indexPath)
        }
    }

    func tableView(
        _ tableView: UITableView,
        heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        switch AddTrackerViewController.Section(rawValue: indexPath.section)! {
        case .colors:
            return 180
        case .emojis:
            return 180
        default:
            return 75
        }
    }

    func tableView(
        _ tableView: UITableView,
        heightForFooterInSection section: Int
    ) -> CGFloat { 0 }
    func tableView(
        _ tableView: UITableView,
        heightForHeaderInSection section: Int
    ) -> CGFloat {
        switch AddTrackerViewController.Section(rawValue: section)! {
        case .colors:
            return 72
        case .emojis:
            return 72
        default:
            return 24
        }
    }
}
