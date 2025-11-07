
import UIKit

final class HomeScreenTabBarController: UITabBarController {

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        configureTabBarAppearance()
        setupTabs()
    }

    // MARK: - Private Methods

    private func configureTabBarAppearance() {
        let topBorderLayer = CALayer()
        topBorderLayer.frame = CGRect(
            x: 0,
            y: 0,
            width: tabBar.frame.size.width,
            height: 0.5
        )
        topBorderLayer.backgroundColor = UIColor.gray.cgColor
        tabBar.layer.addSublayer(topBorderLayer)
    }

    private func setupTabs() {
        let trackersNav = UINavigationController(
            rootViewController: TrackersController()
        )
        trackersNav.navigationBar.prefersLargeTitles = false
        trackersNav.tabBarItem = UITabBarItem(
            title: "Трекеры",
            image: UIImage(resource: .tackersBarIcon),
            selectedImage: UIImage(resource: .tackersBarIcon).withTintColor(.ypBlue)
        )

        let statistics = StatisticsController()
        statistics.tabBarItem = UITabBarItem(
            title: "Статистика",
            image: UIImage(resource: .statsBarIcon),
            selectedImage: UIImage(resource: .statsBarIcon).withTintColor(.ypBlue)
        )

        viewControllers = [trackersNav, statistics]
    }
}
