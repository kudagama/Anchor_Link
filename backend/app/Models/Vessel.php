<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Vessel extends Model
{
    protected $fillable = [
        'vessel_name',
        'imo_number',
        'captain_id',
    ];

    // Relationships

    /**
     * Get the Captain (User) who commands this vessel.
     */
    public function captain()
    {
        return $this->belongsTo(User::class, 'captain_id');
    }

    /**
     * Get the service requests associated with this vessel.
     */
    public function serviceRequests()
    {
        return $this->hasMany(ServiceRequest::class, 'vessel_id');
    }
}
