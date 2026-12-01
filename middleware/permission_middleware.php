<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/bootstrap.php';

function requirePermission(string $permissionCode): void
{
    global $pdo;

    if (!isset($_SESSION['user_id'])) {
        header('Location: ' . APP_URL . '/login.php');
        exit;
    }

    if ($permissionCode === '') {
        http_response_code(403);
        exit('Access denied.');
    }

    $sql = "
        SELECT COUNT(*)
        FROM user_role ur
        INNER JOIN role r ON ur.Role_ID = r.Role_ID
        INNER JOIN role_permission rp ON r.Role_ID = rp.Role_ID
        INNER JOIN permission p ON rp.Permission_ID = p.Permission_ID
        WHERE ur.User_ID = :user_id
          AND r.Role_Status = 'Active'
          AND p.Permission_Code = :permission_code
    ";

    $stmt = $pdo->prepare($sql);

    $stmt->execute([
        'user_id' => $_SESSION['user_id'],
        'permission_code' => $permissionCode
    ]);

    if ((int) $stmt->fetchColumn() < 1) {
        http_response_code(403);
        exit('403 Forbidden: Permission denied.');
    }
}