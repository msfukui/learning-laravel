<?php

declare(strict_types=1);

namespace App\Http\Controllers\Tweet;

use App\Http\Controllers\Controller;
use App\Models\Tweet;
use Illuminate\Http\Request;
use Illuminate\View\View;

class IndexController extends Controller
{
    public function __invoke(Request $request): View
    {
        $tweets = Tweet::query()->orderByDesc('created_at')->get();
        return view('tweet.index')
            ->with('tweets', $tweets);
    }
}
