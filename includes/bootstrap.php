<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/app.php';

error_reporting(E_ALL);
ini_set('log_errors', '1');
ini_set('error_log', LOG_PATH . '/php_errors.log');

if (APP_ENV === 'development') {
    ini_set('display_errors', '1');
} else {
    ini_set('display_errors', '0');
}

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../config/session.php';