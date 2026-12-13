<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreCategoryRequest;
use App\Http\Requests\UpdateCategoryRequest;
use App\Models\Category;

class CategoryController extends Controller
{
    public function index()
    {
        $categories = Category::orderBy('name_en')->get();
        return response()->json([
            'status' => true,
            'data'   => $categories,
        ]);
    }

    public function store(StoreCategoryRequest $request)
    {
        $category = Category::create($request->validated());
        return response()->json([
            'status'  => true,
            'message' => 'Category added',
            'data'    => $category,
        ], 201);
    }

    public function show(Category $category)
    {
        return response()->json([
            'status' => true,
            'data'   => $category,
        ]);
    }

    public function update(UpdateCategoryRequest $request, Category $category)
    {
        $category->update($request->validated());
        return response()->json([
            'status'  => true,
            'message' => 'Category updated',
            'data'    => $category,
        ]);
    }

    public function destroy(Category $category)
    {
        if ($category->books()->exists()) {
            return response()->json([
                'status'  => false,
                'message' => 'This category still has books',
            ], 422);
        }

        $category->delete();
        return response()->json([
            'status'  => true,
            'message' => 'Category deleted',
        ]);
    }
}
