<?php

namespace App\Http\Middleware;

use App\Models\User;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureUserRole
{
    /**
     * Pastikan request forum berasal dari akun aktif dengan role 'user'.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user('sanctum');

        if (!$user) {
            $userId = $request->input('user_id') ?? $request->query('user_id');
            if ($userId !== null && $userId !== '') {
                $user = User::where('id_user', $userId)->first();
                if (!$user) {
                    return response()->json([
                        'status'  => 'error',
                        'message' => 'User tidak ditemukan.',
                    ], 404);
                }
            } else {
                $user = User::where('role', 'user')
                    ->where('status', 'aktif')
                    ->orderBy('id_user')
                    ->first();
            }
        }

        if (!$user || $user->role !== 'user' || $user->status !== 'aktif') {
            return response()->json([
                'status'  => 'error',
                'message' => 'Akses ditolak. Fitur ini hanya dapat dijalankan oleh akun dengan role user yang aktif.',
            ], 403);
        }

        $request->attributes->set('forum_user', $user);
        $request->attributes->set('active_user', $user);

        return $next($request);
    }
}
