<?php

namespace App\Http\Controllers;

use App\Models\Service;
use Illuminate\Http\Request;

class ServiceController extends Controller
{
    public function index()
    {
        $services = Service::orderBy('sort_order')->orderBy('name')->get();
        return view('services.index', compact('services'));
    }

    public function create()
    {
        return view('services.create');
    }

    public function store(Request $request)
    {
        $validated = $this->validateService($request);
        $validated['headers'] = $this->parseHeaders($request->input('headers_raw', ''));
        $validated['is_active']  = $request->boolean('is_active');
        $validated['verify_ssl'] = $request->boolean('verify_ssl');

        Service::create($validated);

        return redirect()->route('dashboard')->with('success', 'Service created successfully.');
    }

    public function show(Service $service)
    {
        $checks = $service->checks()->latest()->limit(50)->get();
        return view('services.show', compact('service', 'checks'));
    }

    public function edit(Service $service)
    {
        return view('services.edit', compact('service'));
    }

    public function update(Request $request, Service $service)
    {
        $validated = $this->validateService($request);
        $validated['headers'] = $this->parseHeaders($request->input('headers_raw', ''));
        $validated['is_active']  = $request->boolean('is_active');
        $validated['verify_ssl'] = $request->boolean('verify_ssl');

        $service->update($validated);

        return redirect()->route('dashboard')->with('success', 'Service updated successfully.');
    }

    public function destroy(Service $service)
    {
        $service->delete();
        return redirect()->route('services.index')->with('success', 'Service deleted.');
    }

    private function validateService(Request $request): array
    {
        return $request->validate([
            'name'                   => 'required|string|max:255',
            'description'            => 'nullable|string',
            'url'                    => 'required|url',
            'method'                 => 'required|in:GET,POST,PUT,PATCH,DELETE,HEAD',
            'body'                   => 'nullable|string',
            'body_type'              => 'required|in:json,form,raw',
            'expected_status_code'   => 'required|integer|min:100|max:599',
            'expected_body_contains' => 'nullable|string|max:500',
            'check_interval'         => 'required|integer|min:10|max:86400',
            'timeout'                => 'required|integer|min:1|max:60',
            'is_active'              => 'sometimes|boolean',
            'verify_ssl'             => 'sometimes|boolean',
            'sort_order'             => 'nullable|integer',
        ]);
    }

    private function parseHeaders(string $raw): array
    {
        $headers = [];
        foreach (explode("\n", trim($raw)) as $line) {
            $line = trim($line);
            if (str_contains($line, ':')) {
                [$key, $value] = explode(':', $line, 2);
                $headers[trim($key)] = trim($value);
            }
        }
        return $headers;
    }
}
