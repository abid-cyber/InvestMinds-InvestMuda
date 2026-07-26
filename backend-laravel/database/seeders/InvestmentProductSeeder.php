<?php

namespace Database\Seeders;

use App\Models\InvestmentProduct;
use Illuminate\Database\Seeder;

class InvestmentProductSeeder extends Seeder
{
    public function run(): void
    {
        $products = [
            [
                'product_name'       => 'Reksa Dana Pasar Uang Aman',
                'product_type'       => 'Reksadana Pasar Uang',
                'risk_level'         => 'Conservative',
                'minimum_investment' => 10000,
            ],
            [
                'product_name'       => 'Pendapatan Tetap Stabil',
                'product_type'       => 'Reksadana Pendapatan Tetap',
                'risk_level'         => 'Moderate',
                'minimum_investment' => 50000,
            ],
            [
                'product_name'       => 'Saham Agresif',
                'product_type'       => 'Reksadana Saham',
                'risk_level'         => 'Aggressive',
                'minimum_investment' => 100000,
            ],
        ];

        foreach ($products as $product) {
            InvestmentProduct::updateOrCreate(
                ['product_name' => $product['product_name']],
                $product
            );
        }
    }
}