<?php

namespace App\Http\Controllers\Tweet\Update;

use App\Http\Controllers\Controller;
use App\Models\Tweet;
use Illuminate\Http\Request;

class IndexController extends Controller
{
    public function __invoke(Request $request)
    {
        $tweetId = (int)$request->route('tweetId');
        $tweet = Tweet::query()->findOrFail($tweetId);
        return view('tweet.update')
            ->with('tweet', $tweet);
    }
}
