<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class LibrarianSeeder extends Seeder
{
    public function run(): void
    {
        User::firstOrCreate(
            ['phone' => '0999999999'],
            [
                'name'     => 'Librarian',
                'email'    => 'librarian@gmail.com',
                'password' => Hash::make('password123'),
                'role'     => 'librarian',
                'email_verified_at' => now(),
                'locale'   => 'ar',
            ]
        );
    }
}
