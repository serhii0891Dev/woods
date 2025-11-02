<link rel="stylesheet" href="{{ asset('css/fancybox.css') }}">
<style>
    /* Product Image Hover Preview */
    .product-image-preview-wrapper {
        position: relative !important;
        overflow: visible !important;
    }

    .product-image-preview {
        position: relative;
        display: inline-block;
        z-index: 1;
    }

    .product-image-preview-tooltip {
        position: fixed !important;
        z-index: 10000 !important;
        pointer-events: none;
        opacity: 0;
        visibility: hidden;
        transition: opacity 0.3s cubic-bezier(0.4, 0, 0.2, 1), 
                    visibility 0.3s cubic-bezier(0.4, 0, 0.2, 1), 
                    transform 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        transform: translateY(-10px) scale(0.9);
        transform-origin: bottom center;
        margin-left: 0;
        max-width: 90vw;
        max-height: 90vh;
    }

    .product-image-preview-wrapper:hover .product-image-preview-tooltip {
        opacity: 1 !important;
        visibility: visible !important;
        transform: translateY(0) scale(1) !important;
    }

    .product-image-preview-tooltip {
        padding: 10px !important;
    }

    .product-image-preview-tooltip img {
        width: 100% !important;
        height: auto !important;
        max-width: 300px !important;
        max-height: 300px !important;
        object-fit: contain;
        border-radius: 8px;
        box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
        border: 3px solid rgba(255, 255, 255, 0.95);
        background: white;
        display: block;
    }

    .product-image-preview-tooltip::after {
        content: '';
        position: absolute;
        bottom: -10px;
        left: 50%;
        transform: translateX(-50%);
        width: 0;
        height: 0;
        border-left: 10px solid transparent;
        border-right: 10px solid transparent;
        border-top: 10px solid rgba(255, 255, 255, 0.95);
        filter: drop-shadow(0 2px 4px rgba(0, 0, 0, 0.1));
        z-index: 10001;
    }

    /* Smooth hover effect on image */
    .product-image-preview-wrapper:hover .product-image-preview {
        transform: scale(1.08);
        z-index: 1;
    }

    /* Ensure tooltip doesn't break layout */
    .fi-ta-table td.product-image-preview-wrapper {
        overflow: visible !important;
    }
    
    .fi-ta-table th:first-child,
    .fi-ta-table td:first-child {
        position: relative;
        overflow: visible !important;
    }
    
    /* Prevent table overflow issues */
    .fi-ta-table-wrapper {
        overflow: visible !important;
    }
    
    .fi-ta-table {
        position: relative;
    }
    
    /* Add vertical padding to product rows */
    .fi-ta-table tbody tr td {
        padding-top: 15px !important;
        padding-bottom: 15px !important;
    }
    
    /* Copy name functionality styles */
    .copy-name-text {
        cursor: pointer;
        transition: color 0.2s ease;
    }
    
    .copy-name-text:hover {
        color: #fbbf24;
    }
    
    .copy-name-icon {
        cursor: pointer;
        margin-left: 5px;
        opacity: 0.6;
        transition: opacity 0.2s ease, transform 0.2s ease;
        display: inline-flex;
        align-items: center;
        vertical-align: middle;
        user-select: none;
    }
    
    .copy-name-icon:hover {
        opacity: 1;
        transform: scale(1.1);
    }
    
    .copy-name-text:hover + .copy-name-icon,
    .copy-name-icon:hover {
        opacity: 1;
    }
</style>

