<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rules\Password;

class RegisterRequest extends FormRequest
{
   
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name'     => ['required', 'string', 'min:2', 'max:100'],
            'phone'    => ['required', 'string','digits:10','unique:users,phone'],
            'email'    => ['nullable', 'email', 'max:150', 'unique:users,email'],
'password' => [
                'required',
                'string',
                Password::min(8)
                    ->letters()   
                    ->mixedCase() 
                    ->numbers()   
                    ->symbols(),  
            ],        
                'locale'   => ['nullable', 'in:ar,en'],
        ];
    }
}