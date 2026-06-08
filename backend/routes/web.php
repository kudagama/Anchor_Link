<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'message' => 'H-Ship REST API Backend',
        'status' => 'online'
    ]);
});
