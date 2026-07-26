<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AiConversation;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class AIController extends Controller
{
    public function chat(Request $request): JsonResponse
    {
        $request->validate([
            'message' => 'required|string|max:1000',
        ]);

        $user = $request->user();
        $userMessage = trim($request->input('message'));

        $riskCategory = $user->riskProfile->category ?? 'Moderate';

        $systemPrompt = "Kamu adalah AI Financial Advisor dari InvestMuda. Pengguna ini memiliki profil risiko: {$riskCategory}.
Aturan Gaya Bahasa & Analisis Maksud:
- Analisis maksud pertanyaan pengguna secara spesifik:
  1. Jika menanyakan definisi/apa itu ('apa itu', 'pengertian', 'definisi'), berikan penjelasan pengertian yang jernih dan mudah dipahami pemula.
  2. Jika menanyakan perbedaan/perbandingan ('beda', 'perbedaan', 'vs', 'dibanding'), berikan perbandingan komparatif yang terstruktur antara instrumen investasi.
  3. Jika menanyakan tips/saran/strategi ('tips', 'saran', 'strategi', 'cara'), berikan saran langkah investasi praktis yang disesuaikan dengan profil risiko pengguna ({$riskCategory}).
  4. Jika menanyakan fitur Auto Round-Up/receh ('roundup', 'receh', 'kembalian', 'pembulatan'), jelaskan mekanisme penabungan recehan otomatis dari belanja harian ke Reksa Dana.
- Jawab secara langsung, ramah, edukatif, dan ringkas.
- JANGAN mengulang salam perkenalan formal di setiap pesan. Berbicaralah santai seperti percakapan chat aktif.
- Tetap patuhi aturan: jangan menjamin keuntungan dan jangan mengambil keputusan investasi otomatis.
Pertanyaan pengguna: {$userMessage}";

        $apiKey = config('services.gemini.key') ?: env('GEMINI_API_KEY');
        $replyText = null;

        if ($apiKey) {
            $models = ['gemini-2.0-flash', 'gemini-1.5-flash', 'gemini-1.5-flash-latest', 'gemini-pro'];
            $versions = ['v1beta', 'v1'];

            foreach ($versions as $version) {
                foreach ($models as $model) {
                    $endpoint = "https://generativelanguage.googleapis.com/{$version}/models/{$model}:generateContent?key={$apiKey}";

                    try {
                        $response = Http::withoutVerifying()
                            ->timeout(12)
                            ->withHeaders(['Content-Type' => 'application/json'])
                            ->post($endpoint, [
                                'contents' => [
                                    [
                                        'parts' => [
                                            ['text' => $systemPrompt],
                                        ],
                                    ],
                                ],
                            ]);

                        if ($response->successful()) {
                            $json = $response->json();
                            $candidateText = $json['candidates'][0]['content']['parts'][0]['text'] ?? null;
                            if ($candidateText) {
                                $replyText = trim($candidateText);
                                break 2;
                            }
                        } else {
                            Log::warning("Gemini API Fail-Safe [{$version}/{$model}]", [
                                'status' => $response->status(),
                                'body' => $response->body(),
                            ]);
                        }
                    } catch (\Exception $e) {
                        Log::error("Gemini API Exception [{$version}/{$model}]", ['error' => $e->getMessage()]);
                    }
                }
            }
        }

        if (!$replyText) {
            $replyText = $this->generateFallbackReply($userMessage, $riskCategory);
        }

        $userConv = AiConversation::create([
            'user_id' => $user->id,
            'role' => 'User',
            'message' => $userMessage,
        ]);

        $assistantConv = AiConversation::create([
            'user_id' => $user->id,
            'role' => 'Assistant',
            'message' => $replyText,
        ]);

        return response()->json([
            'message' => 'AI response generated successfully',
            'data' => [
                'reply' => $replyText,
                'risk_category' => $riskCategory,
                'user_message' => [
                    'id' => $userConv->id,
                    'role' => $userConv->role,
                    'message' => $userConv->message,
                    'created_at' => $userConv->created_at,
                ],
                'assistant_message' => [
                    'id' => $assistantConv->id,
                    'role' => $assistantConv->role,
                    'message' => $assistantConv->message,
                    'created_at' => $assistantConv->created_at,
                ],
            ],
        ]);
    }

    public function history(Request $request): JsonResponse
    {
        $user = $request->user();

        $history = AiConversation::where('user_id', $user->id)
            ->orderBy('created_at', 'asc')
            ->get()
            ->map(function ($conv) {
                return [
                    'id' => $conv->id,
                    'role' => $conv->role,
                    'message' => $conv->message,
                    'created_at' => $conv->created_at,
                ];
            });

        return response()->json([
            'message' => 'Chat history retrieved successfully',
            'data' => [
                'history' => $history,
            ],
        ]);
    }

    private function generateFallbackReply(string $query, string $riskCategory): string
    {
        $lower = strtolower($query);

        if (str_contains($lower, 'roundup') || str_contains($lower, 'round-up') || str_contains($lower, 'receh') || str_contains($lower, 'kembalian') || str_contains($lower, 'pembulatan')) {
            return "Fitur Auto Round-Up InvestMuda secara otomatis membulatkan sisa belanja harian Anda (misal ke kelipatan Rp1.000 atau Rp5.000) dan menyimpannya langsung ke Virtual Wallet. Recehan ini bisa terakumulasi menjadi investasi Reksa Dana tanpa terasa membebani arus kas bulanan Anda!";
        }

        if (str_contains($lower, 'beda') || str_contains($lower, 'perbedaan') || str_contains($lower, 'dibanding') || str_contains($lower, 'vs') || str_contains($lower, 'komparasi')) {
            return "Perbedaan utama instrumen investasi di InvestMuda:\n"
                . "• Reksa Dana Pasar Uang: Risiko sangat rendah, likuiditas tinggi, cocok untuk dana darurat.\n"
                . "• Reksa Dana Pendapatan Tetap: Risiko moderat, potensi imbal hasil stabil dari obligasi.\n"
                . "• Reksa Dana Saham: Risiko tinggi (agresif), potensi pertumbuhan kapital maksimal untuk jangka panjang.\n"
                . "Sebagai investor dengan profil {$riskCategory}, utamakan instrumen yang sesuai dengan batas toleransi risiko Anda!";
        }

        if (str_contains($lower, 'apa itu') || str_contains($lower, 'apa sih') || str_contains($lower, 'pengertian') || str_contains($lower, 'definisi') || str_contains($lower, 'maksud')) {
            if (str_contains($lower, 'saham')) {
                return "Reksa Dana Saham adalah wadah investasi di mana dana dikelola oleh Manajer Investasi profesional untuk dibelikan saham perusahaan publik. Instrumen ini menawarkan imbal hasil paling tinggi namun memiliki tingkat fluktuasi harga yang dinamis.";
            }
            if (str_contains($lower, 'pasar uang')) {
                return "Reksa Dana Pasar Uang adalah investasi pada instrumen pasar uang berjangka pendek (kurang dari 1 tahun) seperti deposito dan obligasi pendek. Sangat stabil, aman, dan cocok untuk menjaga keamanan modal dasar Anda.";
            }
            return "Reksa Dana adalah wadah yang menghimpun dana dari masyarakat pemodal untuk diinvestasikan dalam portofolio efek oleh Manajer Investasi profesional. Cocok untuk pemula karena tidak memerlukan modal besar dan sudah terkelola secara otomatis.";
        }

        if (str_contains($lower, 'tips') || str_contains($lower, 'saran') || str_contains($lower, 'cara') || str_contains($lower, 'langkah') || str_contains($lower, 'strategi') || str_contains($lower, 'rekomendasi') || str_contains($lower, 'pemula')) {
            return "Tips Investasi Khusus Profil {$riskCategory}:\n"
                . "1. Disiplin menabung rutin dari recehan transaksi harian menggunakan Auto Round-Up.\n"
                . "2. Alokasikan saldo ke instrumen reksa dana yang cocok dengan profil risiko {$riskCategory} Anda.\n"
                . "3. Jangan terburu-buru menarik dana; biarkan efek pemupukan investasi berjalan dalam jangka menengah-panjang.\n"
                . "4. Pantau perkembangan portofolio dan tingkatkan target simpanan secara berkala.";
        }

        return "Berdasarkan profil risiko Anda ({$riskCategory}), langkah terbaik adalah memulai dari nominal receh secara rutin via Auto Round-Up, alokasikan ke Reksa Dana pilihan Anda, dan biarkan investasi tumbuh secara bertahap sesuai tujuan finansial Anda.";
    }
}