<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\InvestmentProduct;
use App\Models\InvestmentTarget;
use App\Models\InvestmentTransaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class InvestmentController extends Controller
{
    public function setTarget(Request $request): JsonResponse
    {
        $request->validate([
            'target_amount' => 'required|numeric|min:1000',
        ]);

        $targetAmount = (float) $request->input('target_amount');
        $user = $request->user();

        $target = InvestmentTarget::updateOrCreate(
            ['user_id'       => $user->id],
            ['target_amount' => $targetAmount, 'status' => 'Active']
        );

        return response()->json([
            'message' => 'Target investasi berhasil disimpan',
            'data'    => [
                'target_amount' => (float) $target->target_amount,
                'status'        => $target->status,
                'updated_at'    => $target->updated_at,
            ],
        ]);
    }

    public function getProducts(): JsonResponse
    {
        $products = InvestmentProduct::all()->map(function ($product) {
            return [
                'id'                 => $product->id,
                'product_name'       => $product->product_name,
                'product_type'       => $product->product_type,
                'risk_level'         => $product->risk_level,
                'minimum_investment' => (float) $product->minimum_investment,
            ];
        });

        return response()->json([
            'message' => 'Daftar produk investasi berhasil diambil',
            'data'    => [
                'products' => $products,
            ],
        ]);
    }

    public function buyProduct(Request $request): JsonResponse
    {
        $request->validate([
            'product_id' => 'required|exists:investment_products,id',
            'amount'     => 'required|numeric|min:1000',
        ]);

        $user = $request->user();
        $productId = (int) $request->input('product_id');
        $amount = (float) $request->input('amount');

        $product = InvestmentProduct::findOrFail($productId);

        if ($amount < (float) $product->minimum_investment) {
            return response()->json([
                'message' => 'Minimal pembelian untuk ' . $product->product_name . ' adalah Rp' . number_format($product->minimum_investment, 0, ',', '.'),
            ], 422);
        }

        $wallet = $user->virtualWallet;
        $currentBalance = $wallet ? (float) $wallet->balance : 0.0;

        if ($currentBalance < $amount) {
            return response()->json([
                'message' => 'Saldo Virtual Wallet tidak mencukupi. Saldo Anda saat ini Rp' . number_format($currentBalance, 0, ',', '.') . ', dibutuhkan Rp' . number_format($amount, 0, ',', '.'),
            ], 422);
        }

        return DB::transaction(function () use ($user, $product, $amount, $wallet) {
            $wallet->decrement('balance', $amount);
            $wallet->refresh();

            $transaction = InvestmentTransaction::create([
                'user_id'           => $user->id,
                'product_id'        => $product->id,
                'investment_amount' => $amount,
                'status'            => 'Success',
            ]);

            return response()->json([
                'message' => 'Pembelian produk investasi berhasil!',
                'data'    => [
                    'transaction' => [
                        'id'                => $transaction->id,
                        'product_name'      => $product->product_name,
                        'product_type'      => $product->product_type,
                        'risk_level'        => $product->risk_level,
                        'investment_amount' => (float) $transaction->investment_amount,
                        'status'            => $transaction->status,
                        'created_at'        => $transaction->created_at,
                    ],
                    'virtual_wallet' => [
                        'remaining_balance' => (string) $wallet->balance,
                    ],
                ],
            ]);
        });
    }

    public function getRecommendation(Request $request): JsonResponse
    {
        $user = $request->user();
        $riskProfile = $user->riskProfile;
        $riskCategory = $riskProfile ? $riskProfile->category : 'Moderate';

        $products = InvestmentProduct::all();
        $recommendations = [];

        foreach ($products as $product) {
            $score = 70.0;
            $reason = "Produk ini melengkapi diversifikasi portofolio Anda.";

            $type = strtolower($product->product_type);

            if ($riskCategory === 'Conservative') {
                if (str_contains($type, 'pasar uang')) {
                    $score = 95.0;
                    $reason = "Risiko rendah, cocok untuk dana darurat & menjaga modal.";
                } elseif (str_contains($type, 'pendapatan tetap')) {
                    $score = 75.0;
                    $reason = "Imbal hasil cenderung stabil dengan risiko terukur.";
                } elseif (str_contains($type, 'saham')) {
                    $score = 40.0;
                    $reason = "Volatilitas tinggi, disarankan alokasi kecil saja.";
                }
            } elseif ($riskCategory === 'Moderate') {
                if (str_contains($type, 'pendapatan tetap')) {
                    $score = 95.0;
                    $reason = "Keseimbangan ideal antara pertumbuhan modal & imbal hasil stabil.";
                } elseif (str_contains($type, 'pasar uang')) {
                    $score = 85.0;
                    $reason = "Fondasi penyeimbang portofolio yang sangat aman.";
                } elseif (str_contains($type, 'saham')) {
                    $score = 70.0;
                    $reason = "Potensi imbal hasil lebih tinggi untuk porsi investasi menengah.";
                }
            } elseif ($riskCategory === 'Aggressive') {
                if (str_contains($type, 'saham')) {
                    $score = 95.0;
                    $reason = "Potensi pertumbuhan kapital maksimal sesuai toleransi risiko tinggi Anda.";
                } elseif (str_contains($type, 'pendapatan tetap')) {
                    $score = 80.0;
                    $reason = "Bagus untuk stabilisasi sebagian portofolio investasi.";
                } elseif (str_contains($type, 'pasar uang')) {
                    $score = 60.0;
                    $reason = "Parkir dana sementara saat volatilitas pasar tinggi.";
                }
            }

            $aiRec = \App\Models\AiRecommendation::updateOrCreate(
                [
                    'user_id'    => $user->id,
                    'product_id' => $product->id,
                ],
                [
                    'risk_profile_id'       => $riskProfile?->id,
                    'recommendation_score'  => $score,
                    'recommendation_reason' => $reason,
                ]
            );

            $recommendations[] = [
                'id'                    => $aiRec->id,
                'product_id'            => $product->id,
                'product_name'          => $product->product_name,
                'product_type'          => $product->product_type,
                'risk_level'            => $product->risk_level,
                'minimum_investment'    => (float) $product->minimum_investment,
                'recommendation_score'  => (float) $score,
                'recommendation_reason' => $reason,
            ];
        }

        usort($recommendations, function ($a, $b) {
            return $b['recommendation_score'] <=> $a['recommendation_score'];
        });

        return response()->json([
            'message' => 'Rekomendasi AI berhasil didapatkan',
            'data'    => [
                'risk_category'   => $riskCategory,
                'recommendations' => $recommendations,
            ],
        ]);
    }

    public function portfolio(Request $request): JsonResponse
    {
        $user = $request->user();

        $transactions = InvestmentTransaction::with('product')
            ->where('user_id', $user->id)
            ->where('status', 'Success')
            ->get();

        $grouped = $transactions->groupBy('product_id');

        $portfolioItems = [];
        $totalPortfolioValue = 0.0;

        foreach ($grouped as $productId => $items) {
            $product = $items->first()->product;
            if (!$product) continue;

            $totalAmount = (float) $items->sum('investment_amount');
            $totalPortfolioValue += $totalAmount;

            $portfolioItems[] = [
                'product_id'        => $product->id,
                'product_name'      => $product->product_name,
                'product_type'      => $product->product_type,
                'risk_level'        => $product->risk_level,
                'minimum_investment' => (float) $product->minimum_investment,
                'total_invested'    => $totalAmount,
                'transaction_count' => $items->count(),
            ];
        }

        return response()->json([
            'message' => 'Data portofolio investasi berhasil diambil',
            'data'    => [
                'total_portfolio_value' => $totalPortfolioValue,
                'portfolio'             => $portfolioItems,
            ],
        ]);
    }
}