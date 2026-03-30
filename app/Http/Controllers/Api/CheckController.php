<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Service;
use App\Services\ServiceChecker;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CheckController extends Controller
{
    public function __construct(private ServiceChecker $checker) {}

    // Check a single service now
    public function checkOne(Service $service): JsonResponse
    {
        $check = $this->checker->check($service);
        $service->refresh();

        return response()->json([
            'id'                 => $service->id,
            'status'             => $service->status,
            'last_response_code' => $service->last_response_code,
            'last_response_time' => $service->last_response_time,
            'last_error'         => $service->last_error,
            'last_checked_at'    => $service->last_checked_at?->diffForHumans(),
        ]);
    }

    // Check all active services now
    public function checkAll(): JsonResponse
    {
        $this->checker->checkAll();
        $services = Service::where('is_active', true)->orderBy('sort_order')->get();

        return response()->json($services->map(fn ($s) => [
            'id'                 => $s->id,
            'name'               => $s->name,
            'status'             => $s->status,
            'last_response_code' => $s->last_response_code,
            'last_response_time' => $s->last_response_time,
            'last_error'         => $s->last_error,
            'last_checked_at'    => $s->last_checked_at?->diffForHumans(),
        ]));
    }

    // Poll current status without rechecking
    public function statuses(): JsonResponse
    {
        $services = Service::orderBy('sort_order')->get();

        return response()->json($services->map(fn ($s) => [
            'id'                 => $s->id,
            'name'               => $s->name,
            'status'             => $s->status,
            'last_response_code' => $s->last_response_code,
            'last_response_time' => $s->last_response_time,
            'last_error'         => $s->last_error,
            'last_checked_at'    => $s->last_checked_at?->diffForHumans(),
            'url'                => $s->url,
            'method'             => $s->method,
        ]));
    }
}
