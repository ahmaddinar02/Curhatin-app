<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AssessmentController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\ChatbotController;
use App\Http\Controllers\ForumController;
use App\Http\Controllers\JournalController;
use App\Http\Controllers\MoodController;
use App\Http\Controllers\RelaxationController;

/*
|--------------------------------------------------------------------------
| API Routes - Curhatin App
|--------------------------------------------------------------------------
*/

// === HEALTH CHECK ===
Route::get('/health', function () {
    return response()->json([
        'status'  => 'success',
        'message' => 'Curhatin API is running.',
    ]);
});

// === AUTHENTICATION ROUTES ===
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::put('/profile', [AuthController::class, 'updateProfile']);
Route::put('/profile/password', [AuthController::class, 'changePassword']);

// === JOURNAL ROUTES (Dapat diakses publik atau dengan token) ===
Route::get('/journals', [JournalController::class, 'index']);
Route::get('/journals/trash', [JournalController::class, 'trash']);
Route::post('/journals', [JournalController::class, 'store']);
Route::get('/journals/{id}', [JournalController::class, 'show'])->whereNumber('id');
Route::put('/journals/{id}', [JournalController::class, 'update'])->whereNumber('id');
Route::delete('/journals/{id}', [JournalController::class, 'destroy'])->whereNumber('id');
Route::post('/journals/{id}/restore', [JournalController::class, 'restore'])->whereNumber('id');
Route::delete('/journals/{id}/permanent', [JournalController::class, 'forceDelete'])->whereNumber('id');

// === MOOD TRACKER ROUTES ===
Route::get('/moods/levels', [MoodController::class, 'levels']);
Route::get('/moods', [MoodController::class, 'index']);
Route::post('/moods', [MoodController::class, 'store']);
Route::put('/moods', [MoodController::class, 'store']);
Route::get('/moods/{date}', [MoodController::class, 'show'])->where('date', '\d{4}-\d{2}-\d{2}');
Route::delete('/moods/{date}', [MoodController::class, 'destroy'])->where('date', '\d{4}-\d{2}-\d{2}');

// === FORUM / RUANG DISKUSI ROUTES ===
Route::get('/forum/posts', [ForumController::class, 'index']);
Route::post('/forum/posts', [ForumController::class, 'store']);
Route::get('/forum/posts/{id}', [ForumController::class, 'show'])->whereNumber('id');
Route::delete('/forum/posts/{id}', [ForumController::class, 'destroy'])->whereNumber('id');
Route::post('/forum/posts/{id}/like', [ForumController::class, 'toggleLike'])->whereNumber('id');
Route::get('/forum/posts/{id}/comments', [ForumController::class, 'comments'])->whereNumber('id');
Route::post('/forum/posts/{id}/comments', [ForumController::class, 'storeComment'])->whereNumber('id');

// === ASSESSMENT DASS-21 ROUTES ===
Route::get('/assessments', [AssessmentController::class, 'index']);
Route::post('/assessments', [AssessmentController::class, 'store']);

// === CHATBOT ATHENA ROUTES ===
Route::get('/chatbot/sessions', [ChatbotController::class, 'index']);
Route::post('/chatbot/messages', [ChatbotController::class, 'sendMessage']);
Route::delete('/chatbot/sessions/{id}', [ChatbotController::class, 'destroySession'])->whereNumber('id');

// === RELAXATION / POJOK RELAKSASI ROUTES ===
Route::get('/relaxation/materials', [RelaxationController::class, 'index']);
Route::post('/relaxation/usage', [RelaxationController::class, 'storeUsage']);
Route::post('/relaxation/{id}/like', [RelaxationController::class, 'toggleLike'])->whereNumber('id');

// === PROTECTED ROUTES (Sanctum) ===
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/profile', [AuthController::class, 'profile']);

    Route::get('/user', function (Request $request) {
        return $request->user();
    });
});
