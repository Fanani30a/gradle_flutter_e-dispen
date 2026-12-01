<?php

namespace App\Http\Controllers;

use App\Models\AppNotification;
use App\Services\EDispenDataService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function __construct(private readonly EDispenDataService $dataService)
    {
    }

    public function markAllRead(Request $request): JsonResponse
    {
        $user = $request->user();

        $user->appNotifications()
            ->where('is_read', false)
            ->update([
                'is_read' => true,
                'read_at' => now(),
            ]);

        return response()->json([
            'message' => 'Semua notifikasi ditandai telah dibaca.',
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ]);
    }

    public function markRead(Request $request, AppNotification $notification): JsonResponse
    {
        $user = $request->user();
        abort_unless($notification->user_id === $user->id, 403);

        if (! $notification->is_read) {
            $notification->update([
                'is_read' => true,
                'read_at' => now(),
            ]);
        }

        return response()->json([
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ]);
    }
}
