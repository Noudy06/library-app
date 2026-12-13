<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class UpdateBookRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     * The role:librarian middleware on the route does the checking.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Same rules as StoreBookRequest, with "sometimes" instead of "required":
     * a field is only checked if the app sent it, so an edit can change
     * just the price or just the quantity.
     *
     * @return array<string, ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'name_en' => ['sometimes', 'string', 'max:255'],
            'name_ar' => ['sometimes', 'string', 'max:255'],
            'author_en' => ['sometimes', 'string', 'max:255'],
            'author_ar' => ['sometimes', 'string', 'max:255'],
            'description_en' => ['nullable', 'string'],
            'description_ar' => ['nullable', 'string'],
            'price' => ['sometimes', 'integer', 'min:0'],
            'quantity' => ['sometimes', 'integer', 'min:0'],
        ];
    }
}
