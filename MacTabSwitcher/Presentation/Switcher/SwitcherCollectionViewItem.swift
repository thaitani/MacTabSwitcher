//
//  SwitcherCollectionViewItem.swift
//  MacTabSwitcher
//

import Cocoa

class SwitcherCollectionViewItem: NSCollectionViewItem {
    static let identifier = NSUserInterfaceItemIdentifier("SwitcherCollectionViewItem")

    private var backgroundBox: NSBox!
    private var iconView: NSImageView!
    private var titleLabel: NSTextField!
    private var appNameLabel: NSTextField!

    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 100, height: 110))
        view.wantsLayer = true
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        backgroundBox = NSBox()
        backgroundBox.boxType = .custom
        backgroundBox.cornerRadius = 10
        backgroundBox.borderWidth = 0
        backgroundBox.fillColor = NSColor.white.withAlphaComponent(0.1)
        backgroundBox.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundBox)

        iconView = NSImageView()
        iconView.imageScaling = .scaleProportionallyUpOrDown
        iconView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel = NSTextField(labelWithString: "")
        titleLabel.font = .systemFont(ofSize: 11, weight: .medium)
        titleLabel.textColor = .white
        titleLabel.alignment = .center
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        appNameLabel = NSTextField(labelWithString: "")
        appNameLabel.font = .systemFont(ofSize: 10)
        appNameLabel.textColor = NSColor.white.withAlphaComponent(0.7)
        appNameLabel.alignment = .center
        appNameLabel.lineBreakMode = .byTruncatingTail
        appNameLabel.translatesAutoresizingMaskIntoConstraints = false

        [iconView, titleLabel, appNameLabel].forEach { backgroundBox.addSubview($0!) }

        NSLayoutConstraint.activate([
            backgroundBox.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            backgroundBox.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            backgroundBox.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            backgroundBox.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4),

            iconView.topAnchor.constraint(equalTo: backgroundBox.topAnchor, constant: 12),
            iconView.centerXAnchor.constraint(equalTo: backgroundBox.centerXAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 48),
            iconView.heightAnchor.constraint(equalToConstant: 48),

            titleLabel.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 6),
            titleLabel.leadingAnchor.constraint(equalTo: backgroundBox.leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(equalTo: backgroundBox.trailingAnchor, constant: -4),

            appNameLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            appNameLabel.leadingAnchor.constraint(equalTo: backgroundBox.leadingAnchor, constant: 4),
            appNameLabel.trailingAnchor.constraint(equalTo: backgroundBox.trailingAnchor, constant: -4),
        ])
    }

    func configure(with candidate: WindowCandidate, selected: Bool) {
        iconView.image = candidate.icon
        titleLabel.stringValue = candidate.displayTitle
        appNameLabel.stringValue = candidate.appName
        updateSelectionAppearance(selected: selected)
    }

    private func updateSelectionAppearance(selected: Bool) {
        backgroundBox?.fillColor = selected
            ? NSColor.white.withAlphaComponent(0.3)
            : NSColor.white.withAlphaComponent(0.1)
        backgroundBox?.borderWidth = selected ? 2 : 0
        backgroundBox?.borderColor = selected ? .white : .clear
    }

    override var isSelected: Bool {
        didSet { updateSelectionAppearance(selected: isSelected) }
    }
}
