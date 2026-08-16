<?php

use App\Http\Controllers\Sample\IndexController as SampleIndexController;
use App\Http\Controllers\Tweet\IndexController as TweetIndexController;
use App\Http\Controllers\Tweet\CreateController as TweetCreateController;
use App\Http\Controllers\Tweet\Update\IndexController as TweetUpdateIndexController;
use App\Http\Controllers\Tweet\Update\PutController as TweetUpdatePutController;
use App\Http\Controllers\Tweet\DeleteController as TweetDeleteController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/sample', [SampleIndexController::class, 'show']);
Route::get('/sample/{id}', [SampleIndexController::class, 'showId']);

Route::get('/tweet', TweetIndexController::class)->name('tweet.index');
Route::post('/tweet', TweetCreateController::class)->name('tweet.create');

Route::get('/tweet/{tweetId}', TweetUpdateIndexController::class)->name('tweet.update.index');
Route::put('/tweet/{tweetId}', TweetUpdatePutController::class)->name('tweet.update.put');

Route::delete('/tweet/{tweetId}', TweetDeleteController::class)->name('tweet.delete');
