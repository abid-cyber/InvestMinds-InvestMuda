<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\Api\RiskProfileController;
use App\Http\Controllers\Api\FintechController;
use App\Http\Controllers\Api\RoundUpController;
use App\Http\Controllers\Api\InvestmentController;
use App\Http\Controllers\Api\AIController;
use App\Http\Controllers\Api\GamificationController;
use App\Http\Controllers\Api\ProfileController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/user', function (Request $request) {
        return response()->json([
            'data' => $request->user()->load('virtualWallet'),
        ]);
    });

    Route::get('/dashboard', [DashboardController::class, 'index']);
    Route::get('/profile', [ProfileController::class, 'show']);

    Route::get('/risk/questions', [RiskProfileController::class, 'questions']);
    Route::post('/risk/submit', [RiskProfileController::class, 'submit']);

    Route::get('/fintech', [FintechController::class, 'index']);
    Route::post('/fintech/connect', [FintechController::class, 'connect']);

    Route::put('/roundup/settings', [RoundUpController::class, 'updateSettings']);
    Route::put('/user/roundup-settings', [RoundUpController::class, 'updateSettings']);
    Route::post('/webhook/mock-transaction', [RoundUpController::class, 'mockTransaction']);

    Route::post('/investment/target', [InvestmentController::class, 'setTarget']);
    Route::get('/investment/products', [InvestmentController::class, 'getProducts']);
    Route::post('/investment/buy', [InvestmentController::class, 'buyProduct']);
    Route::get('/investment/recommendation', [InvestmentController::class, 'getRecommendation']);
    Route::get('/investment/portfolio', [InvestmentController::class, 'portfolio']);

    Route::post('/ai/chat', [AIController::class, 'chat']);
    Route::get('/ai/history', [AIController::class, 'history']);

    Route::get('/gamification/status', [GamificationController::class, 'status']);
});