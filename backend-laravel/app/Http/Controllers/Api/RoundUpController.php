<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\RoundUpTransaction;
use App\Models\Transaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class RoundUpController extends Controller
{
    public function updateSettings(Request $request): JsonResponse
    {
        $request->validate([
            'roundup_multiple'  => 'nullable|integer|min:100',
            'is_roundup_active' => 'nullable|boolean',
        ]);

        $user = $request->user();

        if ($request->has('roundup_multiple')) {
            $user->roundup_multiple = (int) $request->input('roundup_multiple');
        }

        if ($request->has('is_roundup_active')) {
            $user->is_roundup_active = (bool) $request->input('is_roundup_active');
        }

        $user->save();

        return response()->json([
            'message' => 'Round-up settings updated successfully',
            'data'    => [
                'roundup_multiple'  => $user->roundup_multiple,
                'is_roundup_active' => (bool) $user->is_roundup_active,
            ],
        ]);
    }

    public function mockTransaction(Request $request): JsonResponse
    {
        $request->validate([
            'merchant_name' => 'required|string|max:255',
            'amount'        => 'required|numeric|min:1',
        ]);

        $user = $request->user();
        $merchantName = $request->input('merchant_name');
        $amount = (float) $request->input('amount');
        $multiple = $user->roundup_multiple ?: 1000;

        $isRoundUpActive = (bool) ($user->is_roundup_active ?? false);
        $hasConnectedAccount = $user->connectedAccounts()->exists();

        if (!$isRoundUpActive) {
            return response()->json([
                'message' => 'Transaksi round-up dilewati karena fitur Auto Round-Up nonaktif.',
                'data'    => [
                    'is_roundup_active'        => false,
                    'has_connected_account'    => $hasConnectedAccount,
                    'is_roundup_processed'    => false,
                    'virtual_wallet'           => [
                        'balance' => (string) ($user->virtualWallet?->balance ?? '0.00'),
                    ],
                    'should_notify_investment' => false,
                ],
            ], 200);
        }

        if ($hasConnectedAccount) {
            $remainder = fmod($amount, $multiple);
            $spareAmount = $remainder > 0 ? ($multiple - $remainder) : 0;
        } else {
            $spareAmount = 0;
        }

        return DB::transaction(function () use ($user, $merchantName, $amount, $multiple, $spareAmount, $isRoundUpActive, $hasConnectedAccount) {
            $transaction = Transaction::create([
                'user_id'       => $user->id,
                'merchant_name' => $merchantName,
                'amount'        => $amount,
            ]);

            $roundUpTransaction = RoundUpTransaction::create([
                'transaction_id' => $transaction->id,
                'user_id'        => $user->id,
                'spare_amount'   => $spareAmount,
            ]);

            $wallet = $user->virtualWallet;
            if (!$wallet) {
                $wallet = $user->virtualWallet()->create(['balance' => 0]);
            }

            if ($spareAmount > 0) {
                $wallet->increment('balance', $spareAmount);
                $wallet->refresh();
            }

            $currentBalance = (float) $wallet->balance;
            $shouldNotify = $currentBalance >= 10000;

            $responseData = [
                'transaction' => [
                    'id'            => $transaction->id,
                    'merchant_name' => $transaction->merchant_name,
                    'amount'        => (float) $transaction->amount,
                    'created_at'    => $transaction->created_at,
                ],
                'roundup' => [
                    'id'           => $roundUpTransaction->id,
                    'multiple'     => $multiple,
                    'spare_amount' => (float) $roundUpTransaction->spare_amount,
                ],
                'virtual_wallet' => [
                    'balance' => (string) $wallet->balance,
                ],
                'is_roundup_active'        => $isRoundUpActive,
                'has_connected_account'    => $hasConnectedAccount,
                'is_roundup_processed'    => ($spareAmount > 0),
                'should_notify_investment' => $shouldNotify,
            ];

            if ($shouldNotify) {
                $responseData['notification_title'] = 'Saldo Siap Diinvestasikan';
                $responseData['notification_message'] = 'Saldo Virtual Wallet Anda telah mencapai Rp10.000. Anda dapat langsung mengalokasikannya ke produk reksa dana pilihan.';
            }

            return response()->json([
                'message' => 'Mock transaction & auto round-up processed successfully',
                'data'    => $responseData,
            ]);
        });
    }
}