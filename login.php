<?php
require_once __DIR__ . '/includes/config.php';
session_start();

if (isset($_SESSION['user_id'])) { header('Location: index.php'); exit; }

$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = trim($_POST['username'] ?? '');
    $password = $_POST['password'] ?? '';

    if ($username && $password) {
        $db   = getDB();
        $stmt = $db->prepare("SELECT * FROM users WHERE username = ?");
        $stmt->execute([$username]);
        $user = $stmt->fetch();

        if ($user && password_verify($password, $user['password'])) {
            $_SESSION['user_id']   = $user['id'];
            $_SESSION['username']  = $user['username'];
            $_SESSION['full_name'] = $user['full_name'];
            $_SESSION['role']      = $user['role'];
            header('Location: index.php');
            exit;
        } else {
            $error = 'Invalid username or password. Please try again.';
        }
    } else {
        $error = 'Please enter both username and password.';
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In — IT Inventory</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="stylesheet" href="assets/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
</head>
<body>
<div class="login-page">

    <!-- Left panel -->
    <div class="login-left">
        <div class="login-left-content">
            <div class="login-logo-mark"><i class="fa-solid fa-network-wired"></i></div>
            <h1>IT Asset<br><span>Inventory</span></h1>
            <p>Centralized management for all your IT equipment — computers, servers, ETR machines, and more.</p>
            <div class="login-features">
                <div class="login-feature">
                    <i class="fa fa-circle-check"></i>
                    <span>Track all equipment across departments</span>
                </div>
                <div class="login-feature">
                    <i class="fa fa-circle-check"></i>
                    <span>Monitor warranties &amp; maintenance schedules</span>
                </div>
                <div class="login-feature">
                    <i class="fa fa-circle-check"></i>
                    <span>ETR machine &amp; peripheral tracking</span>
                </div>
                <div class="login-feature">
                    <i class="fa fa-circle-check"></i>
                    <span>Asset value &amp; depreciation reports</span>
                </div>
            </div>
        </div>
    </div>

    <!-- Right panel -->
    <div class="login-right">
        <div class="login-card">
            <h2 class="login-card-title">Welcome back</h2>
            <p class="login-card-sub">Sign in to your account to continue</p>

            <?php if ($error): ?>
            <div class="alert alert-danger" style="margin-bottom:20px;">
                <span class="alert-icon"><i class="fa fa-circle-exclamation"></i></span>
                <span><?= htmlspecialchars($error) ?></span>
            </div>
            <?php endif; ?>

            <form method="post" autocomplete="off">
                <div class="form-group" style="margin-bottom:14px;">
                    <label for="username">Username</label>
                    <div class="input-group">
                        <i class="fa fa-user input-group-icon"></i>
                        <input type="text" id="username" name="username" class="form-control"
                               value="<?= htmlspecialchars($_POST['username'] ?? '') ?>"
                               placeholder="Enter your username" required autofocus>
                    </div>
                </div>
                <div class="form-group" style="margin-bottom:24px;">
                    <label for="password">Password</label>
                    <div class="input-group" style="position:relative;">
                        <i class="fa fa-lock input-group-icon"></i>
                        <input type="password" id="password" name="password" class="form-control"
                               placeholder="Enter your password" required>
                        <button type="button" class="toggle-pw"><i class="fa fa-eye"></i></button>
                    </div>
                </div>
                <button type="submit" class="btn btn-primary w-100" style="justify-content:center;padding:12px;font-size:15px;">
                    <i class="fa fa-right-to-bracket"></i> Sign In
                </button>
            </form>

            <p style="margin-top:24px;text-align:center;color:var(--muted);font-size:12px;line-height:1.7;border-top:1px solid var(--border);padding-top:16px;">
                Default credentials: <code style="background:#f5f5f5;padding:2px 6px;border-radius:4px;font-family:monospace;">admin</code> / <code style="background:#f5f5f5;padding:2px 6px;border-radius:4px;font-family:monospace;">password</code>
            </p>
        </div>
    </div>
</div>
<script>
document.querySelectorAll('.toggle-pw').forEach(btn => {
    btn.addEventListener('click', () => {
        const input = btn.closest('.input-group').querySelector('input');
        if (input.type === 'password') { input.type = 'text'; btn.innerHTML = '<i class="fa fa-eye-slash"></i>'; }
        else { input.type = 'password'; btn.innerHTML = '<i class="fa fa-eye"></i>'; }
    });
});
</script>
</body>
</html>
