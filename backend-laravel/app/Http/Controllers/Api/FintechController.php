<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ConnectedAccount;
use App\Models\FintechPartner;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FintechController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $partners = FintechPartner::where('status', 'Active')
            ->get()
            ->map(function ($partner) use ($user) {
                $connected = ConnectedAccount::where('user_id', $user->id)
                    ->where('fintech_partner_id', $partner->id)
                    ->first();

                return [
                    'id'                => $partner->id,
                    'fintech_name'      => $partner->fintech_name,
                    'fintech_logo'      => $partner->fintech_logo,
                    'status'            => $partner->status,
                    'is_connected'      => $connected && $connected->connection_status === 'Connected',
                    'connected_account' => $connected ? [
                        'id'                => $connected->id,
                        'account_name'      => $connected->account_name,
                        'connection_status' => $connected->connection_status,
                        'connected_at'      => $connected->created_at,
                    ] : null,
                ];
            });

        return response()->json([
            'message' => 'Fintech partners retrieved successfully',
            'data'    => [
                'fintech_partners' => $partners,
            ],
        ]);
    }

    public function connect(Request $request): JsonResponse
    {
        $request->validate([
            'fintech_partner_id' => 'required|exists:fintech_partners,id',
            'account_name'       => 'required|string|max:255',
        ]);

        $connectedAccount = ConnectedAccount::updateOrCreate(
            [
                'user_id'            => $request->user()->id,
                'fintech_partner_id' => $request->input('fintech_partner_id'),
            ],
            [
                'account_name'      => $request->input('account_name'),
                'connection_status' => 'Connected',
            ]
        );

        $connectedAccount->load('fintechPartner');

        return response()->json([
            'message' => 'Fintech account connected successfully',
            'data'    => [
                'connected_account' => [
                    'id'                => $connectedAccount->id,
                    'fintech_partner'   => $connectedAccount->fintechPartner->fintech_name,
                    'account_name'      => $connectedAccount->account_name,
                    'connection_status' => $connectedAccount->connection_status,
                    'created_at'        => $connectedAccount->created_at,
                ],
            ],
        ]);
    }
}