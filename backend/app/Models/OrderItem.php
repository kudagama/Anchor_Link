<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class OrderItem extends Model
{
    protected $fillable = [
        'request_id',
        'item_name',
        'quantity',
        'unit',
        'supplier_id',
        'status', // 'pending', 'accepted', 'completed', 'rejected'
    ];

    // Relationships

    /**
     * Get the service request this item belongs to.
     */
    public function serviceRequest()
    {
        return $this->belongsTo(ServiceRequest::class, 'request_id');
    }

    /**
     * Get the supplier assigned to fulfill this item.
     */
    public function supplier()
    {
        return $this->belongsTo(Supplier::class, 'supplier_id');
    }
}
