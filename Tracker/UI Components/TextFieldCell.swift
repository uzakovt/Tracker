import UIKit

protocol TextFieldCellDelegate: AnyObject {
    func setTrackerTitle(_ title: String)
    func changeIncreasedLimitErrorState(for state: Bool)
}
final class TextFieldCell: UITableViewCell {
    //MARK: - Variables
    weak var delegate: TextFieldCellDelegate?
    static let id = "TextFieldCell"
    var canSubmit: Bool = true
    let maxLength = 38

    //MARK: - UI Components
    private lazy var textField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Введите название трекера"
        textField.font = .systemFont(ofSize: 17)
        textField.clearButtonMode = .whileEditing
        textField.backgroundColor = .ypLightGray.withAlphaComponent(0.3)
        textField.layer.cornerRadius = 16
        textField.leftView = UIView(
            frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        textField.leftViewMode = .always
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.returnKeyType = .done
        textField.autocorrectionType = .no
        return textField
    }()

    //MARK: - Lifecycle
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        textField.delegate = self
        setupUI()
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    //MARK: - Setup UI
    private func setupUI() {
        contentView.addSubview(textField)
        NSLayoutConstraint.activate([
            textField.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor),
            textField.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor),
            textField.heightAnchor.constraint(equalToConstant: 75),
        ])
    }
}

//MARK: - UITextFieldDelegate
extension TextFieldCell: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        guard let text = textField.text else {
            textField.text = ""
            return true
        }
        if !canSubmit  {
            return false
        } else {
            if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                delegate?.setTrackerTitle(text)
            } else {
                delegate?.setTrackerTitle("")
            }
            textField.resignFirstResponder()
            return true
        }
    }
    func textField(
        _ textField: UITextField, shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else {
            return false
        }
        let updatedText = currentText.replacingCharacters(
            in: stringRange, with: string)

        delegate?.changeIncreasedLimitErrorState(
            for: updatedText.count < maxLength)
        canSubmit = updatedText.count < maxLength

        return true
    }
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        textField.text = ""
        let currentText = textField.text ?? ""
        delegate?.changeIncreasedLimitErrorState(
            for: currentText.count < maxLength)
        canSubmit = currentText.count < maxLength
        return true
    }
}
