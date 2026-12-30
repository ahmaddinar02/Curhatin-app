<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\ChatbotController;
use App\Http\Controllers\ForumController;
use App\Http\Controllers\JournalController;
use App\Http\Controllers\RelaxationController;

/*
|--------------------------------------------------------------------------
| API Routes - Curhatin App
|--------------------------------------------------------------------------
*/

// === AUTHENTICATION ROUTES ===
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// === JOURNAL ROUTES (Dapat diakses publik atau dengan token) ===
Route::get('/journals', [JournalController::class, 'index']);
Route::get('/journals/trash', [JournalController::class, 'trash']);
Route::post('/journals', [JournalController::class, 'store']);
Route::get('/journals/{id}', [JournalController::class, 'show']);
Route::put('/journals/{id}', [JournalController::class, 'update']);
Route::delete('/journals/{id}', [JournalController::class, 'destroy']);
Route::post('/journals/{id}/restore', [JournalController::class, 'restore']);
Route::delete('/journals/{id}/permanent', [JournalController::class, 'forceDelete']);

// === FORUM DISKUSI ROUTES (Hanya untuk akun aktif dengan role 'user') ===
Route::prefix('forum')->middleware('role.user')->group(function () {
    Route::get('/posts', [ForumController::class, 'index']);
    Route::post('/posts', [ForumController::class, 'store']);
    Route::post('/posts/{id}/like', [ForumController::class, 'toggleLike']);
    Route::get('/posts/{id}/comments', [ForumController::class, 'comments']);
    Route::post('/posts/{id}/comments', [ForumController::class, 'storeComment']);
});

// === AI CHATBOT ATHENA ROUTES (Hanya untuk akun aktif dengan role 'user') ===
Route::prefix('chatbot')->middleware('role.user')->group(function () {
    Route::get('/sessions', [ChatbotController::class, 'index']);
    Route::get('/sessions/{id}/messages', [ChatbotController::class, 'messages']);
    Route::post('/messages', [ChatbotController::class, 'sendMessage']);
    Route::delete('/sessions/{id}', [ChatbotController::class, 'destroy']);
});

// === POJOK RELAKSASI ROUTES (Hanya untuk akun aktif dengan role 'user') ===
Route::prefix('relaxation')->middleware('role.user')->group(function () {
    Route::get('/overview', [RelaxationController::class, 'overview']);
    Route::get('/materials', [RelaxationController::class, 'index']);
    Route::get('/meditation', [RelaxationController::class, 'meditation']);
    Route::get('/breathing', [RelaxationController::class, 'breathing']);
    Route::get('/music', [RelaxationController::class, 'music']);
    Route::get('/library', [RelaxationController::class, 'library']);
    Route::get('/stories', [RelaxationController::class, 'stories']);
    Route::get('/materials/{id}', [RelaxationController::class, 'show']);
    Route::post('/materials/{id}/like', [RelaxationController::class, 'toggleLike']);
    Route::get('/sessions', [RelaxationController::class, 'sessions']);
    Route::post('/sessions', [RelaxationController::class, 'startOrLogSession']);
    Route::patch('/sessions/{id}', [RelaxationController::class, 'updateSession']);
    Route::put('/sessions/{id}', [RelaxationController::class, 'updateSession']);
});

// === PROTECTED ROUTES (Sanctum) ===
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/profile', [AuthController::class, 'profile']);
    Route::put('/profile', [AuthController::class, 'updateProfile']);

    Route::get('/user', function (Request $request) {
        return $request->user();
    });
});
