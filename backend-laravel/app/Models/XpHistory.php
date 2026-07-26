<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class XpHistory extends Model
{
    use HasFactory;

    protected $table = 'xp_histories';

    protected $fillable = [
        'user_id',
        'xp_earned',
        'source_activity',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}