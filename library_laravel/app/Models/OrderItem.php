<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class OrderItem extends Model
{
    protected $fillable = [
        'order_id',
        'book_id',
        'quantity',
        'return_date',
        'returned_at',
        'return_requested_at',
    ];

    // بيطلع بكل رد: حالة الكتاب من ناحية الإرجاع
    protected $appends = ['return_state'];

    // returned | return_requested | with_borrower
    public function getReturnStateAttribute(): string
    {
        if ($this->returned_at) {
            return 'returned';
        }

        return $this->return_requested_at ? 'return_requested' : 'with_borrower';
    }

    public function book()
    {
        return $this->belongsTo(Book::class);
    }

    public function order()
    {
        return $this->belongsTo(Order::class);
    }
}