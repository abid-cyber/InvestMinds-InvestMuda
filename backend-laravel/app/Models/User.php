<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

#[Fillable(['name', 'email', 'password', 'phone_number', 'profile_photo', 'status', 'roundup_multiple', 'is_roundup_active', 'current_xp', 'level'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'roundup_multiple' => 'integer',
            'is_roundup_active' => 'boolean',
            'current_xp' => 'integer',
            'level' => 'integer',
        ];
    }

    public function virtualWallet(): HasOne
    {
        return $this->hasOne(VirtualWallet::class);
    }

    public function riskProfile(): HasOne
    {
        return $this->hasOne(RiskProfile::class);
    }

    public function connectedAccounts(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(ConnectedAccount::class);
    }

    public function transactions(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(Transaction::class);
    }

    public function roundUpTransactions(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(RoundUpTransaction::class);
    }

    public function investmentTarget(): HasOne
    {
        return $this->hasOne(InvestmentTarget::class);
    }

    public function investmentTransactions(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(InvestmentTransaction::class);
    }

    public function aiConversations(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(AiConversation::class);
    }

    public function aiRecommendations(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(AiRecommendation::class);
    }

    public function achievements(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(Achievement::class);
    }

    public function xpHistories(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(XpHistory::class);
    }
}