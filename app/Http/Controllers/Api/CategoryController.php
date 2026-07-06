<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class CategoryController extends Controller
{
    // Mengambil semua kategori milik user yang sedang login (Read)
    public function index()
    {
        $categories = Category::where('user_id', auth()->guard('api')->id())->get();

        return response()->json([
            'success' => true,
            'message' => 'Daftar kategori berhasil diambil',
            'data'    => $categories
        ], 200); // 200 OK
    }

    // Menambah kategori baru (Create)
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'type' => 'required|in:income,expense'
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422); // 422 Unprocessable Entity
        }

        $category = Category::create([
            'user_id' => auth()->guard('api')->id(),
            'name'    => $request->name,
            'type'    => $request->type
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Kategori berhasil ditambahkan',
            'data'    => $category
        ], 201); // 201 Created
    }

    // Mengubah data kategori (Update)
    public function update(Request $request, $id)
    {
        $category = Category::where('user_id', auth()->guard('api')->id())->find($id);

        if (!$category) {
            return response()->json(['message' => 'Kategori tidak ditemukan'], 404); // 404 Not Found
        }

        $validator = Validator::make($request->all(), [
            'name' => 'sometimes|required|string|max:255',
            'type' => 'sometimes|required|in:income,expense'
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $category->update($request->all());

        return response()->json([
            'success' => true,
            'message' => 'Kategori berhasil diperbarui',
            'data'    => $category
        ], 200);
    }

    // Menghapus kategori (Delete)
    public function destroy($id)
    {
        $category = Category::where('user_id', auth()->guard('api')->id())->find($id);

        if (!$category) {
            return response()->json(['message' => 'Kategori tidak ditemukan'], 404);
        }

        $category->delete();

        return response()->json([
            'success' => true,
            'message' => 'Kategori berhasil dihapus'
        ], 200);
    }
}
