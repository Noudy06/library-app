<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreOrderRequest extends FormRequest
{
  public const MAX_LOAN_DAYS = 30;
    public function authorize(): bool
    {
        return true;
    }
    public function rules(): array
    {
       $maxDate = now()->addDays(self::MAX_LOAN_DAYS)->toDateString();
        return [
            'location'            => 'required|string|max:255',
            'payment_method'      => 'required|string|max:100',
            'items'               => 'required|array|min:1',
            'items.*.book_id'     => 'required|exists:books,id|distinct',
            'items.*.quantity'    => 'required|integer|min:1',
            'items.*.return_date' => "required|date|after:today|before_or_equal:$maxDate",
        ];
    }

}