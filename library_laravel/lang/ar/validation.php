<?php

return [
    'after' => 'يجب أن يكون :attribute بعد :date',
    'array' => 'يجب أن يكون حقل :attribute قائمة',
    'before_or_equal' => 'يجب ألا يتجاوز :attribute :date',
    'date' => ':attribute ليس تاريخاً صحيحاً',
    'digits' => 'يجب أن يتكون :attribute من :digits أرقام',
    'distinct' => ':attribute مكرر',
    'email' => ':attribute غير صحيح',
    'exists' => ':attribute غير موجود',
    'in' => 'القيمة في حقل :attribute غير صحيحة',
    'integer' => 'يجب أن يكون حقل :attribute عدداً صحيحاً',
    'max' => [
        'string' => 'الحد الأقصى لحقل :attribute هو :max حرفاً',
    ],
    'min' => [
        'array' => 'يجب أن يحتوي حقل :attribute على عنصر واحد على الأقل',
        'numeric' => 'أقل قيمة لحقل :attribute هي :min',
        'string' => 'الحد الأدنى لحقل :attribute هو :min أحرف',
    ],
    'password' => [
        'letters' => 'يجب أن تحتوي كلمة السر على حرف واحد على الأقل',
        'mixed' => 'يجب أن تحتوي كلمة السر على حرف كبير وحرف صغير',
        'numbers' => 'يجب أن تحتوي كلمة السر على رقم واحد على الأقل',
        'symbols' => 'يجب أن تحتوي كلمة السر على رمز واحد على الأقل',
    ],
    'required' => 'حقل :attribute مطلوب',
    'string' => 'يجب أن يكون حقل :attribute نصاً',
    'unique' => ':attribute مستخدم مسبقاً',

    'custom' => [
        'items.*.book_id' => [
            'exists' => 'أحد الكتب في سلتك لم يعد موجوداً في المكتبة',
        ],
        'items.*.return_date' => [
            'after' => 'يجب أن يكون تاريخ الإرجاع بعد اليوم',
        ],
    ],

    'attributes' => [
        'name' => 'الاسم',
        'phone' => 'رقم الهاتف',
        'email' => 'البريد الإلكتروني',
        'password' => 'كلمة السر',
        'login' => 'رقم الهاتف أو البريد الإلكتروني',
        'code' => 'رمز التأكيد',
        'locale' => 'اللغة',
        'name_ar' => 'الاسم بالعربية',
        'name_en' => 'الاسم بالإنكليزية',
        'author_ar' => 'اسم المؤلف بالعربية',
        'author_en' => 'اسم المؤلف بالإنكليزية',
        'description_ar' => 'الوصف بالعربية',
        'description_en' => 'الوصف بالإنكليزية',
        'price' => 'السعر',
        'quantity' => 'الكمية',
        'category_id' => 'التصنيف',
        'location' => 'الموقع',
        'payment_method' => 'طريقة الدفع',
        'payment_status' => 'حالة الدفع',
        'status' => 'حالة الطلب',
        'user_id' => 'المستخدم',
        'items' => 'قائمة الكتب',
        'items.*.book_id' => 'الكتاب',
        'items.*.quantity' => 'الكمية',
        'items.*.return_date' => 'تاريخ الإرجاع',
    ],
];
