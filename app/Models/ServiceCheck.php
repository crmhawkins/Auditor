<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ServiceCheck extends Model
{
    protected $fillable = [
        'service_id', 'status', 'response_code', 'response_time', 'response_body', 'error',
    ];

    public function service()
    {
        return $this->belongsTo(Service::class);
    }
}
