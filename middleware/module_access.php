<?php
declare(strict_types=1);

require_once __DIR__ . '/permission_middleware.php';

function protectModule(string $permissionCode): void
{
    requirePermission($permissionCode);
}