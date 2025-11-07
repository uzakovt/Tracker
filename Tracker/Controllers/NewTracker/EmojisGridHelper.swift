import UIKit

protocol EmojisGridDelegate: AnyObject {
    func setEmoji(_ emoji: String)
}

final class EmojisGridHelper: NSObject, UICollectionViewDelegateFlowLayout,
    UICollectionViewDataSource
{
    weak var delegate: EmojisGridDelegate?
    let emojis: [String] = [
        "🙂", "😻", "🌺", "🐶", "❤️", "😱", "😇", "😡", "🥶", "🤔", "🙌", "🍔", "🥦", "🏓",
        "🥇", "🎸", "🏝", "😪",
    ]

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        emojis.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: EmojiCellForGrid.id,
                for: indexPath
            ) as? EmojiCellForGrid
        else { return UICollectionViewCell() }
        cell.configure(with: emojis[indexPath.item])
        return cell
    }
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let padding: CGFloat = 8
        let spacing: CGFloat = 5
        let itemsPerRow: CGFloat = 6

        let totalSpacing = (itemsPerRow - 1) * spacing + (padding * 2)
        let availableWidth = collectionView.bounds.width - totalSpacing
        let cellWidth = floor(availableWidth / itemsPerRow)

        return CGSize(width: cellWidth, height: cellWidth)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        5
    }
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        0
    }
    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        delegate?.setEmoji(emojis[indexPath.item])
    }
}
