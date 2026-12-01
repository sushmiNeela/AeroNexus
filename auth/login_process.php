<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/bootstrap.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: ../login.php');
    exit;
}

$csrfToken = $_POST['csrf_token'] ?? '';
$sessionToken = $_SESSION['csrf_token'] ?? '';

if (
    !is_string($csrfToken) ||
    !is_string($sessionToken) ||
    $sessionToken === '' ||
    !hash_equals($sessionToken, $csrfToken)
) {
    http_response_code(403);
    exit('Invalid security token. Please reload the login page.');
}

$rawIdentity = $_POST['identity'] ?? null;
$password = $_POST['password'] ?? null;

if (!is_string($rawIdentity) || !is_string($password)) {
    header('Location: ../login.php?error=invalid');
    exit;
}

$identity = trim($rawIdentity);

if (
    $identity === '' ||
    $password === '' ||
    strlen($identity) > 150 ||
    strlen($password) > 1024
) {
    header('Location: ../login.php?error=invalid');
    exit;
}

try {
    $stmt = $pdo->prepare("
        SELECT User_ID, Username, Email, Password_Hash
        FROM system_user
        WHERE (Username = :username OR Email = :email)
          AND Account_Status = 'Active'
        LIMIT 1
    ");

    $stmt->execute([
        'username' => $identity,
        'email' => $identity
    ]);

    $user = $stmt->fetch();

    if (!$user || !password_verify($password, $user['Password_Hash'])) {
        header('Location: ../login.php?error=invalid');
        exit;
    }

    $roleStmt = $pdo->prepare("
        SELECT r.Role_ID, r.Role_Name
        FROM user_role ur
        INNER JOIN role r ON ur.Role_ID = r.Role_ID
        WHERE ur.User_ID = :user_id
          AND r.Role_Status = 'Active'
        ORDER BY r.Role_ID
    ");

    $roleStmt->execute(['user_id' => $user['User_ID']]);
    $roles = $roleStmt->fetchAll();

    if (!$roles) {
        header('Location: ../login.php?error=invalid');
        exit;
    }

    $update = $pdo->prepare("
        UPDATE system_user
        SET Last_Login = NOW()
        WHERE User_ID = :user_id
    ");

    $update->execute(['user_id' => $user['User_ID']]);

    session_regenerate_id(true);

    $_SESSION['user_id'] = (int) $user['User_ID'];
    $_SESSION['username'] = $user['Username'];
    $_SESSION['email'] = $user['Email'];
    $_SESSION['roles'] = array_column($roles, 'Role_Name');

    unset($_SESSION['csrf_token']);

    header('Location: ../dashboard.php');
    exit;

} catch (PDOException $e) {
    error_log('Login database error: ' . $e->getMessage());
    http_response_code(500);
    exit('Login service temporarily unavailable.');
}