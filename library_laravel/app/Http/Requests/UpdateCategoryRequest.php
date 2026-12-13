<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateCategoryRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'name_ar' => ['sometimes', 'string', 'max:255',
                Rule::unique('categories', 'name_ar')->ignore($this->route('category'))],
            'name_en' => ['sometimes', 'string', 'max:255',
                Rule::unique('categories', 'name_en')->ignore($this->route('category'))],
        ];
    }
}
