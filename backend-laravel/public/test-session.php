<?php
// Simple session test script

// Start session
session_start();

echo "<h1>Laravel Session Test</h1>";
echo "<h2>Session ID: " . session_id() . "</h2>";

echo "<h3>Session Data:</h3>";
echo "<pre>";
print_r($_SESSION);
echo "</pre>";

echo "<h3>Cookies:</h3>";
echo "<pre>";
print_r($_COOKIE);
echo "</pre>";

echo "<h3>Request Headers:</h3>";
echo "<pre>";
foreach (getallheaders() as $name => $value) {
    echo "$name: $value\n";
}
echo "</pre>";

// Test setting a session variable
if (!isset($_SESSION['test_count'])) {
    $_SESSION['test_count'] = 0;
}
$_SESSION['test_count']++;
echo "<h3>Visit count this session: " . $_SESSION['test_count'] . "</h3>";
