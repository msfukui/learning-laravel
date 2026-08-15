<?php

use App\Http\Controllers\Sample\IndexController as SampleIndexController;
use App\Http\Controllers\Tweet\IndexController as TweetIndexController;
use App\Http\Controllers\Tweet\CreateController as TweetCreateController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/sample', [SampleIndexController::class, 'show']);
Route::get('/sample/{id}', [SampleIndexController::class, 'showId']);

Route::get('/tweet', TweetIndexController::class)->name('tweet.index');
Route::post('/tweet', TweetCreateController::class)->name('tweet.create');
