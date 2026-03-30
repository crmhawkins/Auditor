<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Service extends Model
{
    protected $fillable = [
        'name', 'description', 'url', 'method', 'headers', 'body', 'body_type',
        'expected_status_code', 'expected_body_contains', 'check_interval',
        'timeout', 'status', 'last_checked_at', 'last_response_code',
        'last_response_time', 'last_response_body', 'last_error',
        'is_active', 'verify_ssl', 'sort_order',
    ];

    protected $casts = [
        'headers' => 'array',
        'is_active' => 'boolean',
        'verify_ssl' => 'boolean',
        'last_checked_at' => 'datetime',
        'last_response_time' => 'float',
    ];

    public function checks()
    {
        return $this->hasMany(ServiceCheck::class);
    }

    public function recentChecks()
    {
        return $this->hasMany(ServiceCheck::class)->latest()->limit(20);
    }

    public function getStatusBadgeClassAttribute(): string
    {
        return match ($this->status) {
            'live'    => 'badge-live',
            'warning' => 'badge-warning',
            'stopped' => 'badge-stopped',
            default   => 'badge-unknown',
        };
    }

    public function getStatusIconAttribute(): string
    {
        return match ($this->status) {
            'live'    => '●',
            'warning' => '▲',
            'stopped' => '■',
            default   => '○',
        };
    }

    public function needsCheck(): bool
    {
        if (!$this->last_checked_at) return true;
        return now()->diffInSeconds($this->last_checked_at) >= $this->check_interval;
    }
}
