<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\AuthController;
use App\Http\Controllers\API\ServiceRequestController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
*/

// Public Authentication Routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Protected Routes (Requires Sanctum Authentication)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'user']);

    // Service Request Routes
    Route::prefix('service-requests')->group(function () {
        Route::post('/', [ServiceRequestController::class, 'store']); // Create request
        Route::get('/', [ServiceRequestController::class, 'index']); // List requests
        Route::get('/{id}', [ServiceRequestController::class, 'show']); // Show request detail
    });
});
