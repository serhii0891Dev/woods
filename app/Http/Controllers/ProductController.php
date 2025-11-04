<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Product;
use App\Models\OldProduct;

class ProductController extends Controller
{
    public function show($id, $slug = null)
    {
        \Log::info('ProductController: Попытка загрузить товар ID: ' . $id . ', slug: ' . $slug);
        try {
            $product = OldProduct::where('id', $id)
                ->where(function($q) {
                    $q->where('online', true)->orWhereNull('online');
                })
                ->with(['categories', 'city', 'country', 'styles', 'materials'])
                ->firstOrFail();
            
            // Если slug не передан или не совпадает, редиректим на правильный URL
            $productSlug = $product->slug ?: \Str::slug($product->name);
            if ($slug !== $productSlug) {
                return redirect()->route('product.show', ['id' => $product->id, 'slug' => $productSlug], 301);
            }
            
            \Log::info('ProductController: Товар найден в продакшн БД: ' . $product->name);

            $similarProducts = OldProduct::where(function($q) {
                    $q->where('online', true)->orWhereNull('online');
                })
                ->where('availability', '!=', 9)
                ->whereHas('categories', function($q) use ($product) {
                $q->whereIn('categories.id', $product->categories->pluck('id'));
            })
            ->where('products.id', '!=', $product->id)
            ->whereIn('availability', [7, 8])
            ->limit(8)
            ->get();

            $weeklyProducts = OldProduct::where(function($q) {
                    $q->where('online', true)->orWhereNull('online');
                })
                ->where('products.id', '!=', $product->id)
                ->where('availability', '!=', 9)
                ->orderBy('priority', 'desc')
                ->limit(24)
                ->get();

            return view('products.show', compact('product', 'similarProducts', 'weeklyProducts'));
        } catch (\Exception $e) {
            \Log::error('ProductController: Ошибка загрузки товара: ' . $e->getMessage());
            \Log::error('ProductController: Stack trace: ' . $e->getTraceAsString());
            abort(404, 'Товар не найден');
        }
    }
}
