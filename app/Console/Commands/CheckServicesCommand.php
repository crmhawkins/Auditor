<?php

namespace App\Console\Commands;

use App\Models\Service;
use App\Services\ServiceChecker;
use Illuminate\Console\Command;

class CheckServicesCommand extends Command
{
    protected $signature   = 'auditor:check {--all : Check all services ignoring interval} {--id= : Check a specific service by ID}';
    protected $description = 'Check monitored service endpoints and update their status';

    public function handle(ServiceChecker $checker): int
    {
        if ($id = $this->option('id')) {
            $service = Service::find($id);
            if (!$service) {
                $this->error("Service ID {$id} not found.");
                return 1;
            }
            $check = $checker->check($service);
            $this->line(sprintf('[%s] %s — %s (%s ms)',
                strtoupper($check->status),
                $service->name,
                $check->response_code ?? 'no response',
                round($check->response_time ?? 0)
            ));
            return 0;
        }

        if ($this->option('all')) {
            $this->info('Checking all active services...');
            $results = $checker->checkAll();
        } else {
            $this->info('Checking services due for a check...');
            $results = $checker->checkDue();
        }

        if (empty($results)) {
            $this->line('No services needed checking.');
            return 0;
        }

        foreach ($results as $serviceId => $check) {
            $service = Service::find($serviceId);
            $status  = strtoupper($check->status);
            $color   = match ($check->status) {
                'live'    => '<fg=green>',
                'warning' => '<fg=yellow>',
                'stopped' => '<fg=red>',
                default   => '',
            };
            $this->line(sprintf("%s[%s]</> %s — HTTP %s (%s ms)%s",
                $color,
                $status,
                $service?->name ?? "Service #{$serviceId}",
                $check->response_code ?? 'N/A',
                round($check->response_time ?? 0),
                $check->error ? " — {$check->error}" : ''
            ));
        }

        $this->newLine();
        $this->info(sprintf('Checked %d service(s).', count($results)));

        return 0;
    }
}
