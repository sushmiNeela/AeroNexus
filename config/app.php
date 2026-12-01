<?php
declare(strict_types=1);

define('APP_NAME', 'AeroNexus');
define('APP_ENV', 'development');
define('APP_URL', 'http://localhost/aeronexus');
define('APP_TIMEZONE', 'Asia/Dhaka');

date_default_timezone_set(APP_TIMEZONE);

define('APP_ROOT', dirname(__DIR__));

define('LOG_PATH', APP_ROOT . '/logs');

if (!is_dir(LOG_PATH)) {
    mkdir(LOG_PATH, 0750, true);
}