<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user()->load('virtualWallet');

        return response()->json([
            'message' => 'Dashboard data retrieved successfully',
            'data'    => [
                'user' => [
                    'id'            => $user->id,
                    'name'          => $user->name,
                    'email'         => $user->email,
                    'phone_number'  => $user->phone_number,
                    'profile_photo' => $user->profile_photo,
                    'status'        => $user->status,
                    'created_at'    => $user->created_at,
                ],
                'wallet' => [
                    'balance' => $user->virtualWallet?->balance ?? '0.00',
                ],
            ],
        ]);
    }
}