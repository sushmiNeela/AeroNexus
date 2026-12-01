<?php
require_once __DIR__ . '/includes/bootstrap.php';

if (isset($_SESSION['user_id'])) {
    header('Location: dashboard.php');
    exit;
}

if (empty($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | AeroNexus</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: Arial, sans-serif;
            color: #eaf3ff;
            background: radial-gradient(circle at top right, #12365c, #071426 55%, #030914);
        }
        .login-card {
            width: min(420px, 92%);
            padding: 38px;
            border: 1px solid #244463;
            border-radius: 18px;
            background: rgba(8, 25, 45, .96);
            box-shadow: 0 20px 60px rgba(0,0,0,.4);
        }
        .brand { text-align: center; margin-bottom: 30px; }
        .brand h1 { margin: 0; color: #51baff; letter-spacing: 2px; }
        .brand p { color: #91a9c2; font-size: 13px; }
        label { display: block; margin: 18px 0 8px; font-size: 13px; }
        input {
            width: 100%; padding: 13px;
            border: 1px solid #294966; border-radius: 8px;
            background: #0b1b2e; color: white; outline: none;
        }
        input:focus { border-color: #42b5ff; }
        .password-wrap { display: flex; gap: 8px; }
        .password-wrap input { flex: 1; min-width: 0; }
        .toggle {
            padding: 0 12px; border: 1px solid #294966;
            border-radius: 8px; background: #132b43;
            color: white; cursor: pointer;
        }
        .submit {
            width: 100%; margin-top: 25px; padding: 14px;
            border: 0; border-radius: 8px;
            background: #168de0; color: white;
            font-weight: bold; cursor: pointer;
        }
        .submit:hover { background: #0877c3; }
        .footer { text-align: center; margin-top: 25px; color: #718ba5; font-size: 11px; }
    </style>
</head>
<body>
    <main class="login-card">
        <div class="brand">
            <h1>AERONEXUS</h1>
            <p>Airline & Airport Operations Management</p>
        </div>

        <?php if (($_GET['error'] ?? '') === 'invalid'): ?>
            <div style="margin-bottom:15px;padding:12px;border-radius:8px;background:#4a1c2b;color:#ffb4c0;font-size:13px;">
                Invalid username or password, or account is inactive.
            </div>
        <?php elseif (($_GET['logout'] ?? '') === 'success'): ?>
            <div style="margin-bottom:15px;padding:12px;border-radius:8px;background:#123c32;color:#9cf0c7;font-size:13px;">
                You have been logged out successfully.
            </div>
        <?php endif; ?>

        <form action="auth/login_process.php" method="POST">
            <input type="hidden" name="csrf_token"
                   value="<?= htmlspecialchars($_SESSION['csrf_token'], ENT_QUOTES, 'UTF-8') ?>">

            <label for="identity">Username or Email</label>
            <input type="text" id="identity" name="identity"
                   placeholder="Enter username or email"
                   autocomplete="username" required>

            <label for="password">Password</label>
            <div class="password-wrap">
                <input type="password" id="password" name="password"
                       placeholder="Enter your password"
                       autocomplete="current-password" required>
                <button class="toggle" type="button"
                        onclick="togglePassword()">Show</button>
            </div>

            <button class="submit" type="submit">SIGN IN</button>
        </form>

        <div class="footer">AeroNexus Management System &copy; 2026</div>
    </main>

    <script>
        function togglePassword() {
            const field = document.getElementById('password');
            const button = document.querySelector('.toggle');
            field.type = field.type === 'password' ? 'text' : 'password';
            button.textContent = field.type === 'password' ? 'Show' : 'Hide';
        }
    </script>
</body>
</html>