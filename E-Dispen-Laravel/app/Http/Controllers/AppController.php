<?php

namespace App\Http\Controllers;

use App\Services\EDispenDataService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class AppController extends Controller
{
    public function __construct(private readonly EDispenDataService $dataService)
    {
    }

    public function index(Request $request): View
    {
        return view('app', [
            'bootstrap' => $this->dataService->buildBootstrapPayload($request->user()),
        ]);
    }

    public function bootstrap(Request $request): JsonResponse
    {
        return response()->json(
            $this->dataService->buildBootstrapPayload($request->user())
        );
    }
}
