<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'email',
        'password',
        'role', // 'captain', 'agent', 'supplier'
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected $casts = [
        'email_verified_at' => 'datetime',
        'password' => 'hashed',
    ];

    // Relationships

    /**
     * Get the Vessel associated with the captain (if role is captain).
     */
    public function vessel()
    {
        return $this->hasOne(Vessel::class, 'captain_id');
    }

    /**
     * Get the Supplier profile associated with the user (if role is supplier).
     */
    public function supplier()
    {
        return $this->hasOne(Supplier::class, 'user_id');
    }
}
