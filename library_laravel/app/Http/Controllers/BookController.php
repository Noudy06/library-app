<?php

namespace App\Http\Controllers;

use App\Models\Book;
use App\Http\Requests\StoreBookRequest;
use App\Http\Requests\UpdateBookRequest;
use Illuminate\Http\Request;
class BookController extends Controller
{
    /**
     * Display a listing of the resource.
     */
 public function index(Request $request)
{
    $query = Book::latest();

    if ($request->filled('category_id')) {
        $query->where('category_id', $request->category_id);
    }

    if ($request->filled('author')) {
        $query->where(function ($q) use ($request) {
            $q->where('author_ar', $request->author)
              ->orWhere('author_en', $request->author);
        });
    }

    if ($request->filled('search')) {
        $word = '%' . $request->search . '%';

        $query->where(function ($q) use ($word) {
            $q->where('name_ar', 'like', $word)
              ->orWhere('name_en', 'like', $word)
              ->orWhere('author_ar', 'like', $word)
              ->orWhere('author_en', 'like', $word)
              ->orWhereHas('category', function ($c) use ($word) {
                  $c->where('name_ar', 'like', $word)
                    ->orWhere('name_en', 'like', $word);
              });
        });
    }

    $books = $query->get();

    return response()->json([
        'status' => true,
        'data'   => $books,
    ]);
}

    /**
     * Store a newly created resource in storage.
     */
    public function store(StoreBookRequest $request)
    {
        $book = Book::create($request->validated());
        return response()->json([
        'status'  => true,
        'message' => __('messages.book_added'),
        'data'    => $book,
        ], 201);
        
    }

    /**
     * Display the specified resource.
     */
    public function show(Book $book)
    {
        // $book was already found from the id in the URL;
        // a missing id never gets here, the app gets 404
        return response()->json([
            'status' => true,
            'data'   => $book,
        ]);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(UpdateBookRequest $request, Book $book)
    {
        $book->update($request->validated());
        return response()->json([
            'status'  => true,
            'message' => __('messages.book_updated'),
            'data'    => $book,
        ]);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Book $book)
    {
        $book->delete();
        return response()->json([
            'status'  => true,
            'message' => __('messages.book_deleted'),
        ]);
    }
}
