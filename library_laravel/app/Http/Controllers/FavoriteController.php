<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreFavoriteRequest;
use App\Models\Book;
use App\Models\Favorite;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    public function index(Request $request)
    {
        $favorites = Favorite::with('book')
            ->where('user_id', $request->user()->id)
            ->latest()
            ->get();

        return response()->json([
            'status' => true,
            'data'   => $favorites,
        ]);
    }

    public function store(StoreFavoriteRequest $request)
    {
        $favorite = Favorite::firstOrCreate([
            'user_id' => $request->user()->id,
            'book_id' => $request->validated()['book_id'],
        ]);

        return response()->json([
            'status'  => true,
            'message' => $favorite->wasRecentlyCreated
                ? 'تمت الإضافة إلى المفضلة'
                : 'الكتاب موجود مسبقاً في المفضلة',
            'data'    => $favorite->load('book'),
        ], $favorite->wasRecentlyCreated ? 201 : 200);
    }

    public function destroy(Request $request, Book $book)
    {
        $deleted = Favorite::where('user_id', $request->user()->id)
            ->where('book_id', $book->id)
            ->delete();

        abort_if(! $deleted, 404, 'الكتاب غير موجود في المفضلة');

        return response()->json([
            'status'  => true,
            'message' => 'تمت الإزالة من المفضلة',
        ]);
    }
}