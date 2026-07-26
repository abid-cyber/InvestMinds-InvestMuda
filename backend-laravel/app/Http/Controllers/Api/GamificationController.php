<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Achievement;
use App\Models\XpHistory;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class GamificationController extends Controller
{
    public function status(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user->achievements()->count() === 0) {
            $this->seedDefaultBadges($user->id);

            if ($user->current_xp === 0) {
                $user->current_xp = 350;
                $user->level = 2;
                $user->save();

                XpHistory::create([
                    'user_id'         => $user->id,
                    'xp_earned'       => 350,
                    'source_activity' => 'Registrasi & Aktivasi Akun InvestMuda',
                ]);
            }
        }

        $currentLevel = $user->level ?: 1;
        $currentXp = $user->current_xp ?: 0;
        $nextLevelXp = $currentLevel * 500;

        $achievements = $user->achievements()
            ->orderBy('created_at', 'asc')
            ->get()
            ->map(function ($badge) {
                return [
                    'id'          => $badge->id,
                    'badge_name'  => $badge->badge_name,
                    'badge_icon'  => $badge->badge_icon,
                    'description' => $badge->description,
                    'unlocked_at' => $badge->created_at,
                ];
            });

        return response()->json([
            'message' => 'Status gamifikasi berhasil diambil',
            'data'    => [
                'user_id'       => $user->id,
                'current_xp'    => $currentXp,
                'level'         => $currentLevel,
                'next_level_xp' => $nextLevelXp,
                'xp_percentage' => min(100.0, round(($currentXp / $nextLevelXp) * 100, 1)),
                'achievements'  => $achievements,
            ],
        ]);
    }

    private function seedDefaultBadges(int $userId): void
    {
        $defaultBadges = [
            [
                'badge_name'  => 'Investor Pemula',
                'badge_icon'  => 'verified_user',
                'description' => 'Berhasil mendaftar dan memulai perjalanan investasi di InvestMuda.',
            ],
            [
                'badge_name'  => 'Konsisten 7 Hari',
                'badge_icon'  => 'auto_awesome',
                'description' => 'Aktif menabung recehan Auto Round-Up selama 7 hari berturut-turut.',
            ],
            [
                'badge_name'  => 'Pahlawan Receh',
                'badge_icon'  => 'savings',
                'description' => 'Mengumpulkan total recehan hingga Rp50.000 dari pembulatan belanja.',
            ],
            [
                'badge_name'  => 'Konektor Fintech',
                'badge_icon'  => 'link',
                'description' => 'Berhasil menghubungkan e-wallet & bank partner ke InvestMuda.',
            ],
            [
                'badge_name'  => 'Visioner Finansial',
                'badge_icon'  => 'flag',
                'description' => 'Menetapkan target impian investasi pertama Anda.',
            ],
        ];

        foreach ($defaultBadges as $badge) {
            Achievement::create([
                'user_id'     => $userId,
                'badge_name'  => $badge['badge_name'],
                'badge_icon'  => $badge['badge_icon'],
                'description' => $badge['description'],
            ]);
        }
    }
}