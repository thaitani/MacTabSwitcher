//
//  SwitcherViewController.swift
//  MacTabSwitcher
//

import Cocoa

class SwitcherViewController: NSViewController {
    private let viewModel: SwitcherViewModel
    private var collectionView: NSCollectionView!

    init(viewModel: SwitcherViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        let effectView = NSVisualEffectView(frame: NSRect(x: 0, y: 0, width: 800, height: 140))
        effectView.material = .hudWindow
        effectView.blendingMode = .behindWindow
        effectView.state = .active
        effectView.wantsLayer = true
        effectView.layer?.cornerRadius = 16
        effectView.layer?.masksToBounds = true
        view = effectView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCollectionView()

        viewModel.onUpdate = { [weak self] in
            self?.reloadData()
        }
    }

    private func setupCollectionView() {
        let layout = NSCollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = NSSize(width: 100, height: 132)
        layout.minimumInteritemSpacing = 4
        layout.sectionInset = NSEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)

        collectionView = NSCollectionView()
        collectionView.collectionViewLayout = layout
        collectionView.dataSource = self
        collectionView.backgroundColors = [.clear]
        collectionView.isSelectable = true
        collectionView.allowsMultipleSelection = false
        collectionView.register(
            SwitcherCollectionViewItem.self,
            forItemWithIdentifier: SwitcherCollectionViewItem.identifier
        )

        let scrollView = NSScrollView()
        scrollView.documentView = collectionView
        scrollView.hasHorizontalScroller = false
        scrollView.hasVerticalScroller = false
        scrollView.drawsBackground = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    private func reloadData() {
        collectionView.reloadData()
        let index = viewModel.selectedIndex
        guard viewModel.candidates.indices.contains(index) else { return }
        let indexPath = IndexPath(item: index, section: 0)
        collectionView.selectItems(at: [indexPath], scrollPosition: .centeredHorizontally)
        // Re-configure visible items to reflect selection state.
        for ip in collectionView.indexPathsForVisibleItems() {
            if let item = collectionView.item(at: ip) as? SwitcherCollectionViewItem {
                let candidate = viewModel.candidates[ip.item]
                item.configure(with: candidate, selected: ip.item == index)
            }
        }
    }
}

extension SwitcherViewController: NSCollectionViewDataSource {
    func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.candidates.count
    }

    func collectionView(
        _ collectionView: NSCollectionView,
        itemForRepresentedObjectAt indexPath: IndexPath
    ) -> NSCollectionViewItem {
        let item = collectionView.makeItem(
            withIdentifier: SwitcherCollectionViewItem.identifier,
            for: indexPath
        ) as! SwitcherCollectionViewItem
        let candidate = viewModel.candidates[indexPath.item]
        item.configure(with: candidate, selected: indexPath.item == viewModel.selectedIndex)
        return item
    }
}
