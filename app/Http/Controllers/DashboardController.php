<?php

namespace App\Http\Controllers;

use App\Models\Service;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function index()
    {
        $services = Service::orderBy('sort_order')->orderBy('name')->get();

        $stats = [
            'total'   => $services->count(),
            'live'    => $services->where('status', 'live')->count(),
            'warning' => $services->where('status', 'warning')->count(),
            'stopped' => $services->where('status', 'stopped')->count(),
            'unknown' => $services->whereIn('status', ['unknown', null])->count(),
        ];

        return view('dashboard', compact('services', 'stats'));
    }
}
