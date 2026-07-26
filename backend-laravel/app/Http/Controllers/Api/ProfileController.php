<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProfileController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        $user = $request->user();

        $user->load([
            'riskProfile',
            'connectedAccounts.fintechPartner',
            'virtualWallet',
            'achievements',
        ]);

        return response()->json([
            'message' => 'Data profil berhasil diambil',
            'data'    => [
                'user' => [
                    'id'                 => $user->id,
                    'name'               => $user->name,
                    'email'              => $user->email,
                    'phone_number'       => $user->phone_number,
                    'profile_photo'      => $user->profile_photo,
                    'status'             => $user->status,
                    'roundup_multiple'   => $user->roundup_multiple,
                    'is_roundup_active'  => (bool) ($user->is_roundup_active ?? true),
                    'current_xp'         => $user->current_xp,
                    'level'              => $user->level,
                    'risk_profile'       => $user->riskProfile,
                    'connected_accounts' => $user->connectedAccounts->map(function ($acc) {
                        return [
                            'id'                => $acc->id,
                            'fintech_name'      => $acc->fintechPartner?->fintech_name,
                            'fintech_logo'      => $acc->fintechPartner?->fintech_logo,
                            'account_name'      => $acc->account_name,
                            'connection_status' => $acc->connection_status,
                        ];
                    }),
                    'virtual_wallet'     => [
                        'balance' => $user->virtualWallet ? (string) $user->virtualWallet->balance : '0.00',
                    ],
                ],
            ],
        ]);
    }
}