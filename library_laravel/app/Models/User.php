<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'phone',
        'email',
        'password',
        'role',
        'locale',
    ];
    protected $hidden = [
        'password',
        'remember_token',
        'email_code',
        'email_code_expires_at',
        'email_code_attempts',
    ];
    
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'email_code_expires_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    public function isLibrarian(): bool
    {
        return $this->role === 'librarian';
    }

    public function isBorrower(): bool
    {
        return $this->role === 'borrower';
    }
}