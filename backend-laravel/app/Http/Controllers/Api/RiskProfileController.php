<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\RiskProfile;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RiskProfileController extends Controller
{
    public function questions(): JsonResponse
    {
        $questions = [
            [
                'id'       => 1,
                'question' => 'Apa tujuan utama Anda berinvestasi?',
                'options'  => [
                    ['label' => 'Menjaga nilai uang dari inflasi', 'score' => 2],
                    ['label' => 'Menabung untuk kebutuhan jangka menengah', 'score' => 5],
                    ['label' => 'Mengembangkan kekayaan jangka panjang', 'score' => 8],
                    ['label' => 'Mendapat keuntungan maksimal secepat mungkin', 'score' => 10],
                ],
            ],
            [
                'id'       => 2,
                'question' => 'Berapa lama jangka waktu investasi yang Anda rencanakan?',
                'options'  => [
                    ['label' => 'Kurang dari 1 tahun', 'score' => 2],
                    ['label' => '1 - 3 tahun', 'score' => 5],
                    ['label' => '3 - 5 tahun', 'score' => 8],
                    ['label' => 'Lebih dari 5 tahun', 'score' => 10],
                ],
            ],
            [
                'id'       => 3,
                'question' => 'Jika nilai investasi Anda turun 20% dalam sebulan, apa yang akan Anda lakukan?',
                'options'  => [
                    ['label' => 'Menjual seluruh investasi', 'score' => 2],
                    ['label' => 'Menjual sebagian investasi', 'score' => 5],
                    ['label' => 'Menahan dan menunggu pemulihan', 'score' => 8],
                    ['label' => 'Menambah investasi karena harga sedang murah', 'score' => 10],
                ],
            ],
            [
                'id'       => 4,
                'question' => 'Seberapa besar pengalaman Anda dalam berinvestasi?',
                'options'  => [
                    ['label' => 'Belum pernah sama sekali', 'score' => 2],
                    ['label' => 'Pernah menabung di deposito/reksadana', 'score' => 5],
                    ['label' => 'Pernah berinvestasi di saham/obligasi', 'score' => 8],
                    ['label' => 'Berpengalaman di berbagai instrumen investasi', 'score' => 10],
                ],
            ],
            [
                'id'       => 5,
                'question' => 'Berapa persentase penghasilan bulanan yang siap Anda investasikan?',
                'options'  => [
                    ['label' => 'Kurang dari 10%', 'score' => 2],
                    ['label' => '10% - 20%', 'score' => 5],
                    ['label' => '20% - 40%', 'score' => 8],
                    ['label' => 'Lebih dari 40%', 'score' => 10],
                ],
            ],
        ];

        return response()->json([
            'message' => 'Risk profiling questions retrieved successfully',
            'data'    => [
                'questions' => $questions,
            ],
        ]);
    }

    public function submit(Request $request): JsonResponse
    {
        $request->validate([
            'total_score' => 'required|integer|min:0',
        ]);

        $totalScore = (int) $request->input('total_score');

        if ($totalScore < 15) {
            $category = 'Conservative';
        } elseif ($totalScore <= 25) {
            $category = 'Moderate';
        } else {
            $category = 'Aggressive';
        }

        $riskProfile = RiskProfile::updateOrCreate(
            ['user_id'     => $request->user()->id],
            ['total_score' => $totalScore, 'category' => $category]
        );

        return response()->json([
            'message' => 'Risk profile saved successfully',
            'data'    => [
                'total_score' => $riskProfile->total_score,
                'category'    => $riskProfile->category,
            ],
        ]);
    }
}