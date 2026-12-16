import UIKit
import ATFOpenAdSDK

// 自渲染示例。广告标识、关闭按钮和操作按钮各自独立，点击区域在控制器中注册。
@objc public final class FeedSelfRenderView: UIStackView {
    @objc public let actionButton = UIButton(type: .system)
    @objc public let closeButton = UIButton(type: .system)

    @objc public init(material: UnifiedNativeAdObject) {
        super.init(frame: .zero)
        axis = .vertical
        spacing = 6

        let header = UIStackView()
        header.alignment = .center
        header.spacing = 6
        let title = label(material.title, size: 16)
        title.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        header.addArrangedSubview(title)
        if let logo = material.adLogoView ?? image(material.adLogoImageURL) {
            logo.widthAnchor.constraint(equalToConstant: 40).isActive = true
            logo.heightAnchor.constraint(equalToConstant: 18).isActive = true
            header.addArrangedSubview(logo)
        }
        header.addArrangedSubview(label("广告", size: 12))
        closeButton.setImage(UIImage(systemName: "xmark.circle"), for: .normal)
        closeButton.accessibilityLabel = "关闭广告"
        closeButton.widthAnchor.constraint(equalToConstant: 36).isActive = true
        header.addArrangedSubview(closeButton)
        addArrangedSubview(header)

        if let media = mediaView(for: material) {
            addArrangedSubview(media)
            let ratio = material.imageWidth > 0 && material.imageHeight > 0
                ? CGFloat(material.imageHeight) / CGFloat(material.imageWidth) : 9.0 / 16
            let columns = (media as? ImageRow)?.arrangedSubviews.count ?? 1
            media.heightAnchor.constraint(equalTo: widthAnchor, multiplier: ratio / CGFloat(max(columns, 1))).isActive = true
        }
        if !material.desc.isEmpty {
            addArrangedSubview(label(material.desc, size: 14))
        }
        actionButton.configuration = .filled()
        actionButton.setTitle(material.atfoAdButtonText ?? "查看详情", for: .normal)
        addArrangedSubview(actionButton)
    }

    public required init(coder: NSCoder) {
        fatalError("请用 init(material:) 创建广告卡片")
    }

    private func label(_ text: String, size: CGFloat) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: size)
        label.numberOfLines = 2
        return label
    }

    private final class ImageRow: UIStackView {}

    private func mediaView(for material: UnifiedNativeAdObject) -> UIView? {
        if let view = material.mediaView { return view }
        if let video = material.videoInfo, let url = URL(string: video.videoURL) {
            return FeedVideoRenderView(url: url, duration: video.videoDuration, reporter: material.atfoVideoReporter)
        }
        if material.atfoMaterialType == .multiImage {
            let images = material.mediaUrlList.prefix(3).compactMap { image($0) }
            if !images.isEmpty {
                let row = ImageRow(arrangedSubviews: images)
                row.spacing = 4
                row.distribution = .fillEqually
                return row
            }
        }
        return image(material.imageUrl) ?? image(material.mediaUrlList.first) ?? image(material.iconUrl)
    }

    private func image(_ address: String?) -> UIImageView? {
        guard let address, let url = URL(string: address), url.scheme != nil else { return nil }
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        view.clipsToBounds = true
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        Task { [weak view] in
            guard let (data, _) = try? await URLSession.shared.data(from: url) else { return }
            view?.image = UIImage(data: data)
        }
        return view
    }
}
