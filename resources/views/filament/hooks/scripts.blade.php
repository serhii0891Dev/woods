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
        let shouldUpdateImages = false;
        let shouldUpdateIcons = false;
        mutations.forEach(function(mutation) {
            if (mutation.addedNodes.length > 0) {
                for (let node of mutation.addedNodes) {
                    if (node.nodeType === 1) {
                        if (node.classList?.contains('product-image-preview') ||
                            node.querySelector?.('.product-image-preview')) {
                            shouldUpdateImages = true;
                        }
                        if (node.tagName === 'TD' || node.querySelector?.('td')) {
                            shouldUpdateIcons = true;
                        }
                    }
                }
            }
        });
        if (shouldUpdateImages) {
            setTimeout(initImagePreview, 100);
        }
        if (shouldUpdateIcons) {
            setTimeout(addCopyIconsToNames, 100);
        }
    });
    
    observer.observe(document.body, {
        childList: true,
        subtree: true
    });
    
    // Add copy icons to product names
    function addCopyIconsToNames() {
        // Find all name cells - try multiple selectors
        const nameCells = document.querySelectorAll('.fi-ta-table tbody tr td:nth-child(2), .fi-ta-table tbody td[wire\\:key*="name"]');
        
        nameCells.forEach(function(cell) {
            // Skip if already processed
            if (cell.dataset.copyProcessed === 'true') return;
            
            // Find the text label (now without link since url(null) was set)
            const labelSpan = cell.querySelector('.fi-ta-text-item-label');
            if (!labelSpan) return;
            
            // Get product name from label text
            const productName = labelSpan.textContent?.trim() || '';
            if (!productName || productName === '') return;
            
            // Check if icon already exists
            if (cell.querySelector('.copy-name-icon')) return;
            
            // Create icon wrapper
            const iconWrapper = document.createElement('span');
            iconWrapper.className = 'copy-name-icon-wrapper';
            
            // Create SVG icon (Heroicon clipboard outline style)
            const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
            svg.setAttribute('fill', 'none');
            svg.setAttribute('viewBox', '0 0 24 24');
            svg.setAttribute('stroke-width', '2');
            svg.setAttribute('stroke', 'currentColor');
            svg.classList.add('w-4', 'h-4');
            
            // Path for clipboard outline icon
            const path1 = document.createElementNS('http://www.w3.org/2000/svg', 'path');
            path1.setAttribute('stroke-linecap', 'round');
            path1.setAttribute('stroke-linejoin', 'round');
            path1.setAttribute('d', 'M15.666 3.888A2.25 2.25 0 0013.5 2.25h-3c-1.03 0-1.9.693-2.166 1.638m7.332 0c.055.194.084.4.084.612v0a.75.75 0 01-.75.75H9a.75.75 0 01-.75-.75v0c0-.212.03-.418.084-.612m7.332 0c.646.049 1.288.11 1.927.184 1.1.128 1.907 1.077 1.907 2.185V19.5a2.25 2.25 0 01-2.25 2.25H6.75A2.25 2.25 0 014.5 19.5V6.257c0-1.108.806-2.057 1.907-2.185a48.208 48.208 0 011.927-.184');
            
            svg.appendChild(path1);
            
            // Create icon span
            const icon = document.createElement('span');
            icon.className = 'copy-name-icon';
            icon.setAttribute('data-name', productName);
            icon.setAttribute('title', 'Кликните чтобы скопировать');
            icon.appendChild(svg);
            
            iconWrapper.appendChild(icon);
            
            // Insert icon right after the label span (inside fi-ta-text-item div)
            const textItem = cell.querySelector('.fi-ta-text-item');
            if (textItem) {
                // Insert space and icon after label
                const space = document.createTextNode('\u00A0'); // Non-breaking space
                textItem.insertBefore(space, labelSpan.nextSibling);
                textItem.insertBefore(iconWrapper, space.nextSibling);
            } else {
                // Fallback: insert after labelSpan parent
                const space = document.createTextNode('\u00A0');
                labelSpan.parentNode.insertBefore(space, labelSpan.nextSibling);
                labelSpan.parentNode.insertBefore(iconWrapper, space.nextSibling);
            }
            
            cell.dataset.copyProcessed = 'true';
        });
    }
    
    // Copy functionality - separate handler for copy icon clicks
    function handleCopyIconClick(e) {
        // Check if click is on copy icon or inside it (SVG, path, etc.)
        let copyIcon = e.target.closest('.copy-name-icon');
        
        // If not found, try to find via wrapper
        if (!copyIcon) {
            const wrapper = e.target.closest('.copy-name-icon-wrapper');
            if (wrapper) {
                copyIcon = wrapper.querySelector('.copy-name-icon');
            }
        }
        
        // If still not found, check if click is on SVG/path inside icon
        if (!copyIcon) {
            const svg = e.target.closest('svg');
            if (svg) {
                copyIcon = svg.closest('.copy-name-icon');
            }
        }
        
        if (!copyIcon) return false;
        
        // Prevent navigation
        e.preventDefault();
        e.stopPropagation();
        e.stopImmediatePropagation();
        
        const productName = copyIcon.getAttribute('data-name');
        if (!productName) {
            console.error('Product name not found on copy icon');
            return false;
        }
        
        // Copy to clipboard
        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(productName).then(function() {
                const row = copyIcon.closest('tr');
                showCopyFeedback(copyIcon, row);
            }).catch(function(err) {
                console.error('Failed to copy: ', err);
                const row = copyIcon.closest('tr');
                fallbackCopyTextToClipboard(productName, copyIcon, row);
            });
        } else {
            const row = copyIcon.closest('tr');
            fallbackCopyTextToClipboard(productName, copyIcon, row);
        }
        
        return false;
    }
    
    // Prevent navigation for photo and name columns
    function preventNavigationForPhotoAndName() {
        // Handle copy icon clicks first
        document.addEventListener('click', handleCopyIconClick, true);
        
        // Then handle other clicks in photo/name columns
        document.addEventListener('click', function(e) {
            // Skip if this is a copy icon click (already handled)
            if (e.target.closest('.copy-name-icon') || e.target.closest('.copy-name-icon-wrapper')) {
                return;
            }
            
            // Check if click is in first column (photo) or second column (name)
            const cell = e.target.closest('td');
            if (!cell) return;
            
            const row = cell.closest('tr');
            if (!row) return;
            
            // Get all cells in this row
            const cells = Array.from(row.querySelectorAll('td'));
            const cellIndex = cells.indexOf(cell);
            
            // If click is on first column (photo) or second column (name) - prevent navigation
            if (cellIndex === 0 || cellIndex === 1) {
                // If click is on photo or name cell, prevent navigation
                const link = e.target.closest('a');
                if (link) {
                    e.preventDefault();
                    e.stopPropagation();
                    e.stopImmediatePropagation();
                    return false;
                }
            }
        }, true); // Use capture phase to catch before navigation
    }
    
    // Copy product name to clipboard functionality
    function initCopyName() {
        // Add icons first
        addCopyIconsToNames();
        
        // Navigation prevention is handled in preventNavigationForPhotoAndName
    }
    
    // Show copy feedback
    function showCopyFeedback(icon, row) {
        if (!icon) return;
        
        // Save original icon content (SVG HTML)
        const originalHTML = icon.innerHTML;
        const originalOpacity = icon.style.opacity || '';
        const originalColor = icon.style.color || '';
        
        // Create checkmark SVG
        const checkmarkSVG = `
            <svg fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4" style="color: #10b981;">
                <path stroke-linecap="round" stroke-linejoin="round" d="M4.5 12.75l6 6 9-13.5"></path>
            </svg>
        `;
        
        // Replace icon with checkmark
        icon.innerHTML = checkmarkSVG;
        icon.style.opacity = '1';
        icon.style.color = '#10b981';
        
        // Also highlight the text
        if (row) {
            const textElement = row.querySelector('.copy-name-text');
            if (textElement) {
                const originalTextColor = textElement.style.color;
                textElement.style.color = '#10b981';
                textElement.style.transition = 'color 0.3s ease';
                
                setTimeout(function() {
                    textElement.style.color = originalTextColor;
                }, 1500);
            }
        }
        
        // Restore original icon after delay
        setTimeout(function() {
            icon.innerHTML = originalHTML;
            icon.style.opacity = originalOpacity;
            icon.style.color = originalColor;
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
    
    // Prevent navigation for photo and name columns
    preventNavigationForPhotoAndName();
    
    // Re-initialize when Livewire updates
    if (window.Livewire) {
        Livewire.hook('morph.updated', () => {
            setTimeout(function() {
                addCopyIconsToNames();
            }, 100);
        });
        Livewire.hook('morph.added', () => {
            setTimeout(function() {
                addCopyIconsToNames();
            }, 100);
        });
    }
})();
</script>

