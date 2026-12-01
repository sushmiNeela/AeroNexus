<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/bootstrap.php';

function requireRole(array $allowedRoles): void
{
    if (!isset($_SESSION['user_id'])) {
        header('Location: ' . APP_URL . '/login.php');
        exit;
    }

    $userRoles = $_SESSION['roles'] ?? [];

    if (!is_array($userRoles)) {
        http_response_code(403);
        exit('Access denied.');
    }

    foreach ($allowedRoles as $role) {
        if (in_array($role, $userRoles, true)) {
            return;
        }
    }

    http_response_code(403);
    exit('403 Forbidden: You do not have permission to access this page.');
}