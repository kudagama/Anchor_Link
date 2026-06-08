<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ServiceRequest extends Model
{
    protected $fillable = [
        'vessel_id',
        'status', // 'pending', 'approved', 'in_progress', 'completed', 'cancelled'
        'total_disbursement',
    ];

    // Relationships

    /**
     * Get the Vessel that requested this service.
     */
    public function vessel()
    {
        return $this->belongsTo(Vessel::class, 'vessel_id');
    }

    /**
     * Get the order items (individual services/provisions) within this request.
     */
    public function items()
    {
        return $this->hasMany(OrderItem::class, 'request_id');
    }
}
