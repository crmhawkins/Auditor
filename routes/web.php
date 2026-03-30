<?php

use App\Http\Controllers\DashboardController;
use App\Http\Controllers\ServiceController;
use App\Http\Controllers\Api\CheckController;
use Illuminate\Support\Facades\Route;

Route::get('/', [DashboardController::class, 'index'])->name('dashboard');

Route::resource('services', ServiceController::class);

// API routes for live-checking
Route::prefix('api')->group(function () {
    Route::get('/statuses', [CheckController::class, 'statuses'])->name('api.statuses');
    Route::post('/check-all', [CheckController::class, 'checkAll'])->name('api.check-all');
    Route::post('/check/{service}', [CheckController::class, 'checkOne'])->name('api.check-one');
});
