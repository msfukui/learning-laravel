<?php

namespace App\Http\Controllers\Tweet;

use App\Http\Controllers\Controller;
use App\Models\Tweet;
use Illuminate\Http\Request;

class DeleteController extends Controller
{
    public function __invoke(Request $request)
    {
        Tweet::destroy($request->tweetId);
        return redirect()->route('tweet.index')
            ->with('feedback.success', 'つぶやきを削除しました');
    }
}
