<?php

return [
    'custom' => [
        'items.*.book_id' => [
            'exists' => 'One of the books in your cart is no longer in the library',
        ],
    ],

    'attributes' => [
        'phone' => 'phone number',
        'login' => 'phone number or email',
        'name_ar' => 'Arabic name',
        'name_en' => 'English name',
        'author_ar' => 'Arabic author name',
        'author_en' => 'English author name',
        'description_ar' => 'Arabic description',
        'description_en' => 'English description',
        'category_id' => 'category',
        'user_id' => 'user',
        'items' => 'book list',
        'items.*.book_id' => 'book',
        'items.*.quantity' => 'quantity',
        'items.*.return_date' => 'return date',
    ],
];
