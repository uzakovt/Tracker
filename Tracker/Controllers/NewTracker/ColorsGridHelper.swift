import UIKit

protocol ColorsGridDelegate: AnyObject {
    func setColor(_ color: UIColor)
}

final class ColorsGridHelper: NSObject, UICollectionViewDelegateFlowLayout,
    UICollectionViewDataSource
{
    weak var delegate: ColorsGridDelegate?
    let colors: [UIColor] = [
        .CS_01, .CS_02, .CS_03, .CS_04,
        .CS_05, .CS_06, .CS_07, .CS_08,
        .CS_09, .CS_10, .CS_11, .CS_12,
        .CS_13, .CS_14, .CS_15, .CS_16,
        .CS_17, .CS_18,
    ]

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        colors.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ColorCellForGrid.id,
                for: indexPath
            ) as? ColorCellForGrid
        else { return UICollectionViewCell() }
        cell.setColor(with: colors[indexPath.item])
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
        5
    }
    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        delegate?.setColor(colors[indexPath.item])
    }
}
