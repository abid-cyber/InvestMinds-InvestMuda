<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('connected_accounts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->foreignId('fintech_partner_id')->constrained('fintech_partners')->onDelete('cascade');
            $table->string('account_name');
            $table->enum('connection_status', ['Connected', 'Disconnected'])->default('Connected');
            $table->timestamps();

            $table->unique(['user_id', 'fintech_partner_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('connected_accounts');
    }
};