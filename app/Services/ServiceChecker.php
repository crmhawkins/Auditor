<?php

namespace App\Services;

use App\Models\Service;
use App\Models\ServiceCheck;
use Illuminate\Support\Facades\Http;
use Illuminate\Http\Client\RequestException;

class ServiceChecker
{
    public function check(Service $service): ServiceCheck
    {
        $startTime = microtime(true);
        $status = 'stopped';
        $responseCode = null;
        $responseBody = null;
        $responseTime = null;
        $error = null;

        try {
            $headers = $service->headers ?? [];
            $timeout = $service->timeout ?? 10;
            $method = strtolower($service->method);

            $request = Http::timeout($timeout)->withHeaders($headers);

            // Skip SSL verification if disabled for this service (useful for self-signed certs / IP-based HTTPS)
            if (isset($service->verify_ssl) && !$service->verify_ssl) {
                $request = $request->withoutVerifying();
            }

            // Set body for methods that support it
            if (in_array($service->method, ['POST', 'PUT', 'PATCH']) && $service->body) {
                if ($service->body_type === 'form') {
                    $request = $request->asForm();
                    $decoded = json_decode($service->body, true) ?? [];
                    $response = $request->$method($service->url, $decoded);
                } elseif ($service->body_type === 'json') {
                    $request = $request->withBody($service->body, 'application/json');
                    $response = $request->$method($service->url);
                } else {
                    $request = $request->withBody($service->body, 'text/plain');
                    $response = $request->$method($service->url);
                }
            } else {
                $response = $request->$method($service->url);
            }
            $responseTime = round((microtime(true) - $startTime) * 1000, 2);
            $responseCode = $response->status();
            $responseBody = substr($response->body(), 0, 2000);

            // Determine status
            $codeMatch = $responseCode === $service->expected_status_code;
            $bodyMatch = true;

            if ($service->expected_body_contains) {
                $bodyMatch = str_contains($responseBody, $service->expected_body_contains);
            }

            if ($codeMatch && $bodyMatch) {
                $status = 'live';
            } else {
                $status = 'warning';
                if (!$codeMatch) {
                    $error = "Expected status {$service->expected_status_code}, got {$responseCode}";
                }
                if (!$bodyMatch) {
                    $error = ($error ? $error . '. ' : '') . "Response body does not contain expected string";
                }
            }
        } catch (\Illuminate\Http\Client\ConnectionException $e) {
            $responseTime = round((microtime(true) - $startTime) * 1000, 2);
            $status = 'stopped';
            $error = 'Connection error: ' . $e->getMessage();
        } catch (\Exception $e) {
            $responseTime = round((microtime(true) - $startTime) * 1000, 2);
            $status = 'stopped';
            $error = $e->getMessage();
        }

        // Save check history
        $check = ServiceCheck::create([
            'service_id'    => $service->id,
            'status'        => $status,
            'response_code' => $responseCode,
            'response_time' => $responseTime,
            'response_body' => $responseBody,
            'error'         => $error,
        ]);

        // Update service last status
        $service->update([
            'status'             => $status,
            'last_checked_at'    => now(),
            'last_response_code' => $responseCode,
            'last_response_time' => $responseTime,
            'last_response_body' => $responseBody,
            'last_error'         => $error,
        ]);

        // Keep only last 100 checks per service
        ServiceCheck::where('service_id', $service->id)
            ->orderBy('id', 'desc')
            ->skip(100)
            ->take(PHP_INT_MAX)
            ->delete();

        return $check;
    }

    public function checkAll(): array
    {
        $services = Service::where('is_active', true)->get();
        $results = [];

        foreach ($services as $service) {
            $results[$service->id] = $this->check($service);
        }

        return $results;
    }

    public function checkDue(): array
    {
        $services = Service::where('is_active', true)->get()->filter(fn ($s) => $s->needsCheck());
        $results = [];

        foreach ($services as $service) {
            $results[$service->id] = $this->check($service);
        }

        return $results;
    }
}
