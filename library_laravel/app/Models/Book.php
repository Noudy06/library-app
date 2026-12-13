<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
class Book extends Model
{
    protected $fillable = [
        "name_ar",
        "name_en",
        "author_ar",
        "author_en",
        "description_ar",
        "description_en",
        "price",
        "quantity"
    ];
}
