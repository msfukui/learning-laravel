<?php

declare(strict_types=1);

namespace App\Http\Controllers\Sample;

use App\Http\Controllers\Controller;

class IndexController extends Controller
{
    public function show(): string
    {
        return 'Hello';
    }

    public function showId(string $id): string
    {
        return "Hello $id";
    }
}
