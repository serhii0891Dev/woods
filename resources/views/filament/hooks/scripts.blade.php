<script src="{{ asset('js/fancybox.umd.js') }}"></script>
<script>
(function() {
    'use strict';
    
    function initImagePreview() {
        const imageElements = document.querySelectorAll('.product-image-preview');
        
        imageElements.forEach(function(element) {
            // Skip if already initialized
            if (element.dataset.previewInitialized === 'true') {
                return;
            }
            
            // Find the actual img tag
            const img = element.tagName === 'IMG' ? element : element.querySelector('img');
            if (!img || !img.src) return;
            
            const imgSrc = img.src;
            
            // Find the table cell
            let cell = element.closest('td');
            if (!cell) return;
            
            // Create wrapper if doesn't exist
            if (!cell.classList.contains('product-image-preview-wrapper')) {
                cell.classList.add('product-image-preview-wrapper');
                cell.style.position = 'relative';
            }
            
            // Create tooltip if doesn't exist
            let tooltip = cell.querySelector('.product-image-preview-tooltip');
            if (!tooltip) {
                tooltip = document.createElement('div');
                tooltip.className = 'product-image-preview-tooltip';
                const tooltipImg = document.createElement('img');
                tooltipImg.src = imgSrc;
                tooltipImg.alt = '';
                tooltipImg.loading = 'lazy';
                tooltip.appendChild(tooltipImg);
                cell.appendChild(tooltip);
            }
            
            // Position tooltip on hover using fixed positioning
            cell.addEventListener('mouseenter', function() {
                const rect = cell.getBoundingClientRect();
                const scrollX = window.pageXOffset || document.documentElement.scrollLeft;
                const scrollY = window.pageYOffset || document.documentElement.scrollTop;
                
                // Wait for image to load to get actual dimensions
                const tooltipImg = tooltip.querySelector('img');
                if (tooltipImg.complete) {
                    positionTooltip();
                } else {
                    tooltipImg.addEventListener('load', positionTooltip, { once: true });
                }
                
                function positionTooltip() {
                    // Force tooltip to be visible to get dimensions
                    tooltip.style.visibility = 'visible';
                    tooltip.style.opacity = '0';
                    
                    const tooltipRect = tooltip.getBoundingClientRect();
                    
                    // Center horizontally relative to cell center
                    const cellCenterX = rect.left + rect.width / 2;
                    let left = cellCenterX - tooltipRect.width / 2;
                    
                    // ALWAYS position ABOVE the cell
                    let top = rect.top + scrollY - tooltipRect.height - 15;
                    
                    // Adjust if tooltip goes off screen horizontally
                    const viewportWidth = window.innerWidth;
                    const padding = 10;
                    if (left < padding) {
                        left = padding;
                    } else if (left + tooltipRect.width > viewportWidth - padding) {
                        left = viewportWidth - tooltipRect.width - padding;
                    }
                    
                    // If tooltip goes off screen at top, adjust but keep above
                    if (top < scrollY + padding) {
                        top = scrollY + padding;
                    }
                    
                    tooltip.style.left = left + 'px';
                    tooltip.style.top = top + 'px';
                }
            });
            
            // Hide tooltip when mouse leaves
            cell.addEventListener('mouseleave', function() {
                // Tooltip will hide automatically via CSS
            });
            
            // Mark as initialized
            element.dataset.previewInitialized = 'true';
        });
    }
    
    // Initialize on page load
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initImagePreview);
    } else {
        initImagePreview();
    }
    
    // Re-initialize when Filament Livewire updates
    if (window.Livewire) {
        Livewire.hook('morph.updated', () => {
            setTimeout(initImagePreview, 100);
        });
        Livewire.hook('morph.added', () => {
            setTimeout(initImagePreview, 100);
        });
    }
    
    // Also listen for DOM mutations (for SPA navigation)
    const observer = new MutationObserver(function(mutations) {
        let shouldUpdate = false;
        mutations.forEach(function(mutation) {
            if (mutation.addedNodes.length > 0) {
                for (let node of mutation.addedNodes) {
                    if (node.nodeType === 1 && (
                        node.classList?.contains('product-image-preview') ||
                        node.querySelector?.('.product-image-preview')
                    )) {
                        shouldUpdate = true;
                        break;
                    }
                }
            }
        });
        if (shouldUpdate) {
            setTimeout(initImagePreview, 100);
        }
    });
    
    observer.observe(document.body, {
        childList: true,
        subtree: true
    });
})();
</script>

