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
    
    // Copy product name to clipboard functionality
    function initCopyName() {
        document.addEventListener('click', function(e) {
            const copyElement = e.target.closest('.copy-name-icon') || e.target.closest('.copy-name-text');
            if (!copyElement) return;
            
            const productName = copyElement.getAttribute('data-name');
            if (!productName) return;
            
            e.preventDefault();
            e.stopPropagation();
            
            // Find the icon element for feedback
            const row = copyElement.closest('tr') || copyElement.closest('td');
            const icon = row ? row.querySelector('.copy-name-icon') : copyElement;
            
            // Copy to clipboard
            if (navigator.clipboard && navigator.clipboard.writeText) {
                navigator.clipboard.writeText(productName).then(function() {
                    // Show feedback
                    showCopyFeedback(icon, row);
                }).catch(function(err) {
                    console.error('Failed to copy: ', err);
                    // Fallback for older browsers
                    fallbackCopyTextToClipboard(productName, icon, row);
                });
            } else {
                // Fallback for older browsers
                fallbackCopyTextToClipboard(productName, icon, row);
            }
        });
    }
    
    // Show copy feedback
    function showCopyFeedback(icon, row) {
        if (!icon) return;
        
        const originalOpacity = icon.style.opacity;
        const originalText = icon.textContent;
        icon.style.opacity = '1';
        icon.textContent = '✓';
        icon.style.color = '#10b981';
        
        // Also highlight the text
        if (row) {
            const textElement = row.querySelector('.copy-name-text');
            if (textElement) {
                const originalColor = textElement.style.color;
                textElement.style.color = '#10b981';
                textElement.style.transition = 'color 0.3s ease';
                
                setTimeout(function() {
                    textElement.style.color = originalColor;
                }, 1500);
            }
        }
        
        setTimeout(function() {
            icon.textContent = originalText;
            icon.style.opacity = originalOpacity;
            icon.style.color = '';
        }, 1500);
    }
    
    // Fallback copy method
    function fallbackCopyTextToClipboard(text, icon, row) {
        const textArea = document.createElement('textarea');
        textArea.value = text;
        textArea.style.position = 'fixed';
        textArea.style.left = '-999999px';
        textArea.style.top = '-999999px';
        document.body.appendChild(textArea);
        textArea.focus();
        textArea.select();
        
        try {
            const successful = document.execCommand('copy');
            if (successful) {
                showCopyFeedback(icon, row);
            }
        } catch (err) {
            console.error('Fallback copy failed: ', err);
        }
        
        document.body.removeChild(textArea);
    }
    
    // Initialize copy functionality
    initCopyName();
    
    // Re-initialize when Livewire updates
    if (window.Livewire) {
        Livewire.hook('morph.updated', () => {
            // Copy functionality is event-based, no need to re-init
        });
    }
})();
</script>

