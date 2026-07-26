<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class InvestmentProduct extends Model
{
    use HasFactory;

    protected $fillable = [
        'product_name',
        'product_type',
        'risk_level',
        'minimum_investment',
    ];

    public function investmentTransactions(): HasMany
    {
        return $this->hasMany(InvestmentTransaction::class, 'product_id');
    }
}