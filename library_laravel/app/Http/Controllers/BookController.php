<?php

namespace App\Http\Controllers;

use App\Models\Book;
use App\Http\Requests\StoreBookRequest;
use App\Http\Requests\UpdateBookRequest;

class BookController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $books = Book::latest()->get();   // newest first

        return response()->json([
            'status' => true,
            'data'   => $books,
        ]);                                // no code given = 200
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(StoreBookRequest $request)
    {
        $book = Book::create($request->validated());
        return response()->json([
        'status'  => true,
        'message' => 'Book added',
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
            'message' => 'Book updated',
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
            'message' => 'Book deleted',
        ]);
    }
}
