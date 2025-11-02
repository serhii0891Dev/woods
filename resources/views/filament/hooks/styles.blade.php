<link rel="stylesheet" href="{{ asset('css/fancybox.css') }}">
<style>
    /* Product Image Hover Preview */
    .product-image-preview-wrapper {
        position: relative !important;
    }

    .product-image-preview {
        position: relative;
        display: inline-block;
    }

    .product-image-preview-tooltip {
        position: absolute;
        z-index: 9999;
        pointer-events: none;
        opacity: 0;
        visibility: hidden;
        transition: opacity 0.3s cubic-bezier(0.4, 0, 0.2, 1), 
                    visibility 0.3s cubic-bezier(0.4, 0, 0.2, 1), 
                    transform 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        transform: translateY(-10px) scale(0.9);
        bottom: calc(100% + 15px);
        transform-origin: bottom center;
        margin-left: 0;
    }

    .product-image-preview-wrapper:hover .product-image-preview-tooltip {
        opacity: 1;
        visibility: visible;
        transform: translateY(0) scale(1);
    }

    .product-image-preview-tooltip img {
        width: 300px;
        height: 300px;
        object-fit: cover;
        border-radius: 8px;
        box-shadow: 0 20px 60px rgba(0, 0, 0, 0.4);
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
    }
</style>

