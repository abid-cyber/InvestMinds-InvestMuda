<?php

namespace Database\Seeders;

use App\Models\FintechPartner;
use Illuminate\Database\Seeder;

class FintechPartnerSeeder extends Seeder
{
    public function run(): void
    {
        $partners = [
            [
                'fintech_name' => 'GoPay',
                'fintech_logo' => 'https://upload.wikimedia.org/wikipedia/commons/8/86/Gopay_logo.svg',
                'status'       => 'Active',
            ],
            [
                'fintech_name' => 'OVO',
                'fintech_logo' => 'https://upload.wikimedia.org/wikipedia/commons/e/eb/Logo_ovo_purple.svg',
                'status'       => 'Active',
            ],
            [
                'fintech_name' => 'DANA',
                'fintech_logo' => 'https://upload.wikimedia.org/wikipedia/commons/7/72/Logo_dana_blue.svg',
                'status'       => 'Active',
            ],
            [
                'fintech_name' => "Livin' by Mandiri",
                'fintech_logo' => 'https://upload.wikimedia.org/wikipedia/commons/a/ad/Bank_Mandiri_logo_2016.svg',
                'status'       => 'Active',
            ],
        ];

        foreach ($partners as $partner) {
            FintechPartner::updateOrCreate(
                ['fintech_name' => $partner['fintech_name']],
                $partner
            );
        }
    }
}