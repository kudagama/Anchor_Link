<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Supplier extends Model
{
    protected $fillable = [
        'user_id',
        'company_name',
        'business_reg_no',
        'service_type',
        'is_verified',
    ];

    protected $casts = [
        'is_verified' => 'boolean',
    ];

    // Relationships

    /**
     * Get the User associated with this supplier profile.
     */
    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    /**
     * Get the order items routed to this supplier.
     */
    public function orderItems()
    {
        return $this->hasMany(OrderItem::class, 'supplier_id');
    }
}
