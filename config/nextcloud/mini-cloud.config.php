<?php

$trustedDomains = getenv('NEXTCLOUD_TRUSTED_DOMAINS') ?: 'localhost 127.0.0.1';

$CONFIG = [
    'trusted_domains' => preg_split('/\s+/', trim($trustedDomains)),
    'default_phone_region' => 'RU',
    'maintenance_window_start' => 1,
    'filelocking.enabled' => true,
    'auth.bruteforce.protection.enabled' => true,
    'ratelimit.protection.enabled' => true,
    'trashbin_retention_obligation' => 'auto, 30',
    'versions_retention_obligation' => 'auto, 30',
    'skeletondirectory' => '',
    'overwritehost' => getenv('OVERWRITE_HOST') ?: '',
    'overwriteprotocol' => getenv('OVERWRITE_PROTOCOL') ?: 'https',
    'overwrite.cli.url' => getenv('OVERWRITE_CLI_URL') ?: 'https://localhost:8081',
    'trusted_proxies' => ['127.0.0.1', '::1', '172.16.0.0/12'],
    'forwarded_for_headers' => ['HTTP_X_FORWARDED_FOR', 'HTTP_CF_CONNECTING_IP'],
    'redis' => [
        'host' => 'redis',
        'port' => 6379,
        'password' => getenv('REDIS_HOST_PASSWORD') ?: '',
    ],
    'log_type' => 'file',
    'logfile' => '/var/www/html/data/nextcloud.log',
    'loglevel' => 2,
    'updater.release.channel' => 'stable',
];
