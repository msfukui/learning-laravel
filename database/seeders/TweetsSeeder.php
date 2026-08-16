<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Models\Tweet;
use Illuminate\Database\Seeder;

class TweetsSeeder extends Seeder
{
    public function run(): void
    {
        Tweet::factory()->count(10)->create();
    }
}
