<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('services', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->text('description')->nullable();
            $table->string('url');
            $table->string('method')->default('GET');
            $table->json('headers')->nullable();
            $table->text('body')->nullable();
            $table->string('body_type')->default('json');
            $table->integer('expected_status_code')->default(200);
            $table->string('expected_body_contains')->nullable();
            $table->integer('check_interval')->default(60);
            $table->integer('timeout')->default(10);
            $table->string('status')->default('unknown');
            $table->timestamp('last_checked_at')->nullable();
            $table->integer('last_response_code')->nullable();
            $table->float('last_response_time')->nullable();
            $table->text('last_response_body')->nullable();
            $table->text('last_error')->nullable();
            $table->boolean('is_active')->default(true);
            $table->integer('sort_order')->default(0);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('services');
    }
};
