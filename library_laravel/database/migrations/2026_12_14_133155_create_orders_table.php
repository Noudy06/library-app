<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->enum('status', ['preparing', 'shipped', 'received', 'cancelled'])->default('preparing');
            $table->enum('payment_status', ['unpaid', 'paid'])->default('unpaid');
            $table->string('location');
            $table->string('payment_method');
            $table->string('cancel_reason', 30)->nullable();
            $table->json('shortage_details')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};
