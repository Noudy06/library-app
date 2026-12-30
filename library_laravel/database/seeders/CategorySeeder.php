<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            'رواية' => 'Novel',
            'سيرة'  => 'Biography',
            'تاريخ' => 'History',
            'أدب'   => 'Literature',
        ];

        foreach ($categories as $ar => $en) {
            Category::firstOrCreate(['name_ar' => $ar], ['name_en' => $en]);
        }
    }
}
