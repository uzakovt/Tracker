import UIKit

final class HomeScreenTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        let topBorderLayer = CALayer()
        topBorderLayer.frame = CGRectMake(
            0, 0, self.tabBar.frame.size.width, 0.5)
        topBorderLayer.backgroundColor = UIColor.gray.cgColor
        self.tabBar.layer.addSublayer(topBorderLayer)

        let trackersNav = UINavigationController(
            rootViewController: TrackersController())
        trackersNav.navigationBar.prefersLargeTitles = false
        trackersNav.tabBarItem = UITabBarItem(
            title: "Трекеры", image: UIImage(resource: .tackersBarIcon),
            selectedImage: UIImage(resource: .tackersBarIcon).withTintColor(
                .ypBlue)
        )

        let statistics = StatisticsController()
        statistics.tabBarItem = UITabBarItem(
            title: "Статистика", image: UIImage(resource: .statsBarIcon),
            selectedImage: UIImage(resource: .statsBarIcon).withTintColor(
                .ypBlue)
        )

        viewControllers = [trackersNav, statistics]
    }
}
