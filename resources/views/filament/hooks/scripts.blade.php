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
            
            // Position tooltip on hover
            cell.addEventListener('mouseenter', function() {
                const rect = cell.getBoundingClientRect();
                const tooltipRect = tooltip.getBoundingClientRect();
                const scrollLeft = window.pageXOffset || document.documentElement.scrollLeft;
                
                // Center horizontally relative to cell
                let left = (rect.width / 2) - (tooltipRect.width / 2);
                
                // Adjust if tooltip goes off screen
                const viewportWidth = window.innerWidth;
                const tooltipLeft = rect.left + left;
                if (tooltipLeft < 10) {
                    left = 10 - rect.left;
                } else if (tooltipLeft + tooltipRect.width > viewportWidth - 10) {
                    left = viewportWidth - 10 - tooltipRect.width - rect.left;
                }
                
                tooltip.style.left = left + 'px';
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

