import SwiftUI

/// A layout that arranges its children in a flowing manner, wrapping to new lines as needed
struct FlowLayout: Layout {
    let spacing: CGFloat
    
    init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        
        let width = proposal.width ?? 0
        var height: CGFloat = 0
        var currentRowWidth: CGFloat = 0
        var currentRowHeight: CGFloat = 0
        
        for subview in subviews {
            let subviewSize = subview.sizeThatFits(.unspecified)
            
            if currentRowWidth + subviewSize.width + (currentRowWidth > 0 ? spacing : 0) > width {
                // Start new row
                height += currentRowHeight + (height > 0 ? spacing : 0)
                currentRowWidth = subviewSize.width
                currentRowHeight = subviewSize.height
            } else {
                // Add to current row
                currentRowWidth += subviewSize.width + (currentRowWidth > 0 ? spacing : 0)
                currentRowHeight = max(currentRowHeight, subviewSize.height)
            }
        }
        
        height += currentRowHeight
        return CGSize(width: width, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        
        var currentPoint = bounds.origin
        var currentRowHeight: CGFloat = 0
        
        for subview in subviews {
            let subviewSize = subview.sizeThatFits(.unspecified)
            
            if currentPoint.x + subviewSize.width > bounds.maxX {
                // Start new row
                currentPoint.x = bounds.origin.x
                currentPoint.y += currentRowHeight + spacing
                currentRowHeight = 0
            }
            
            subview.place(at: currentPoint, proposal: ProposedViewSize(subviewSize))
            currentPoint.x += subviewSize.width + spacing
            currentRowHeight = max(currentRowHeight, subviewSize.height)
        }
    }
}
