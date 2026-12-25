<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    protected $fillable = [
        'user_id',
        'status',
        'payment_status',
        'location',
        'payment_method',
        'cancel_reason',
        'shortage_details',
    ];

    protected $casts = [
        'shortage_details' => 'array',
    ];

    // بيطلع بكل رد: هل الطلب بانتظار قرار المستعير؟
    protected $appends = ['awaiting_decision'];

    public function getAwaitingDecisionAttribute(): bool
    {
        return $this->status === 'preparing' && !empty($this->shortage_details);
    }

    public function items()
    {
        return $this->hasMany(OrderItem::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}