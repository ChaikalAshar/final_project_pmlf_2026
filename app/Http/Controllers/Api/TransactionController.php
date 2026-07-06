<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Transaction;
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class TransactionController extends Controller
{
    // 1. Mengambil semua data transaksi milik user yang sedang login (Read)
    public function index()
    {
        // Menggunakan Eager Loading ('with') untuk menyertakan data relasi kategori
        $transactions = Transaction::with('category')
            ->where('user_id', auth()->guard('api')->id())
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Daftar transaksi berhasil diambil',
            'data'    => $transactions
        ], 200); // 200 OK
    }

    // 2. Mencatat transaksi arus kas baru (Create)
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'category_id'      => 'required|exists:categories,id',
            'amount'           => 'required|numeric|min:0',
            'description'      => 'nullable|string|max:255',
            'transaction_date' => 'required|date',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422); // 422 Bad Request/Validation Fail
        }

        // Validasi Keamanan: Pastikan category_id yang dikirim benar-benar milik user yang login
        $categoryOwned = Category::where('id', $request->category_id)
            ->where('user_id', auth()->guard('api')->id())
            ->exists();

        if (!$categoryOwned) {
            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak. Kategori tidak valid atau bukan milik Anda.'
            ], 403); // 403 Forbidden
        }

        $transaction = Transaction::create([
            'user_id'          => auth()->guard('api')->id(),
            'category_id'      => $request->category_id,
            'amount'           => $request->amount,
            'description'      => $request->description,
            'transaction_date' => $request->transaction_date,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil dicatat',
            'data'    => $transaction->load('category')
        ], 201); // 201 Created
    }

    // 3. Melihat detail satu transaksi berdasarkan ID
    public function show($id)
    {
        $transaction = Transaction::with('category')
            ->where('user_id', auth()->guard('api')->id())
            ->find($id);

        if (!$transaction) {
            return response()->json([
                'success' => false,
                'message' => 'Transaksi tidak ditemukan'
            ], 404); // 404 Not Found
        }

        return response()->json([
            'success' => true,
            'data'    => $transaction
        ], 200);
    }

    // 4. Memperbarui catatan transaksi (Update)
    public function update(Request $request, $id)
    {
        $transaction = Transaction::where('user_id', auth()->guard('api')->id())->find($id);

        if (!$transaction) {
            return response()->json([
                'success' => false,
                'message' => 'Transaksi tidak ditemukan'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'category_id'      => 'sometimes|required|exists:categories,id',
            'amount'           => 'sometimes|required|numeric|min:0',
            'description'      => 'nullable|string|max:255',
            'transaction_date' => 'sometimes|required|date',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        // Jika mengubah kategori, pastikan kategori baru tersebut adalah milik user ini
        if ($request->has('category_id')) {
            $categoryOwned = Category::where('id', $request->category_id)
                ->where('user_id', auth()->guard('api')->id())
                ->exists();

            if (!$categoryOwned) {
                return response()->json([
                    'success' => false,
                    'message' => 'Kategori baru tidak valid.'
                ], 403);
            }
        }

        $transaction->update($request->all());

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil diperbarui',
            'data'    => $transaction->load('category')
        ], 200);
    }

    // 5. Menghapus catatan transaksi (Delete)
    public function destroy($id)
    {
        $transaction = Transaction::where('user_id', auth()->guard('api')->id())->find($id);

        if (!$transaction) {
            return response()->json([
                'success' => false,
                'message' => 'Transaksi tidak ditemukan'
            ], 404);
        }

        $transaction->delete();

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil dihapus'
        ], 200);
    }
}
