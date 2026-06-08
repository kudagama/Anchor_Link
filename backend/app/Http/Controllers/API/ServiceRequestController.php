<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\ServiceRequest;
use App\Models\OrderItem;
use App\Models\Vessel;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class ServiceRequestController extends Controller
{
    /**
     * Display a listing of service requests based on user role.
     */
    public function index(Request $request)
    {
        $user = $request->user();

        if ($user->role === 'captain') {
            // Captains view requests for their vessel
            $vessel = Vessel::where('captain_id', $user->id)->first();
            if (!$vessel) {
                return response()->json([
                    'success' => false,
                    'message' => 'No vessel assigned to this captain.'
                ], 404);
            }
            $requests = ServiceRequest::where('vessel_id', $vessel->id)
                ->with('items.supplier')
                ->orderBy('created_at', 'desc')
                ->get();
        } elseif ($user->role === 'supplier') {
            // Suppliers view items assigned to them
            $supplier = $user->supplier;
            if (!$supplier) {
                return response()->json([
                    'success' => false,
                    'message' => 'No supplier profile setup.'
                ], 404);
            }
            $requests = ServiceRequest::whereHas('items', function ($query) use ($supplier) {
                $query->where('supplier_id', $supplier->id);
            })
            ->with(['vessel.captain', 'items' => function ($query) use ($supplier) {
                $query->where('supplier_id', $supplier->id);
            }])
            ->orderBy('created_at', 'desc')
            ->get();
        } else {
            // Agents view all requests in the system
            $requests = ServiceRequest::with('vessel.captain', 'items.supplier')
                ->orderBy('created_at', 'desc')
                ->get();
        }

        return response()->json([
            'success' => true,
            'data' => $requests
        ], 200);
    }

    /**
     * Store a newly created Service Request in the database.
     * Processes a dynamic multi-item payload.
     */
    public function store(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'captain') {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized. Only Vessel Captains can create service requests.'
            ], 403);
        }

        $vessel = Vessel::where('captain_id', $user->id)->first();
        if (!$vessel) {
            return response()->json([
                'success' => false,
                'message' => 'No vessel found assigned to this captain.'
            ], 404);
        }

        // Validate payload
        $validator = Validator::make($request->all(), [
            'items' => 'required|array|min:1',
            'items.*.item_name' => 'required|string|max:255',
            'items.*.quantity' => 'required|integer|min:1',
            'items.*.unit' => 'required|string|max:50',
            'items.*.supplier_id' => 'required|integer|exists:suppliers,id',
            'items.*.estimated_cost' => 'nullable|numeric|min:0', // Optional cost per item
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        // Perform creation in database transaction
        DB::beginTransaction();

        try {
            // 1. Calculate total disbursement
            $totalDisbursement = 0.00;
            foreach ($request->items as $item) {
                if (isset($item['estimated_cost'])) {
                    $totalDisbursement += $item['estimated_cost'] * $item['quantity'];
                }
            }

            // 2. Create the main Service Request
            $serviceRequest = ServiceRequest::create([
                'vessel_id' => $vessel->id,
                'status' => 'pending',
                'total_disbursement' => $totalDisbursement,
            ]);

            // 3. Create the individual order items (allowing different suppliers)
            foreach ($request->items as $item) {
                OrderItem::create([
                    'request_id' => $serviceRequest->id,
                    'item_name' => $item['item_name'],
                    'quantity' => $item['quantity'],
                    'unit' => $item['unit'],
                    'supplier_id' => $item['supplier_id'],
                    'status' => 'pending',
                ]);
            }

            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Service request created successfully.',
                'data' => $serviceRequest->load('items.supplier', 'vessel')
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Failed to create service request.',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Display the specified service request details.
     */
    public function show(Request $request, $id)
    {
        $serviceRequest = ServiceRequest::with('vessel.captain', 'items.supplier')->find($id);

        if (!$serviceRequest) {
            return response()->json([
                'success' => false,
                'message' => 'Service request not found.'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $serviceRequest
        ], 200);
    }
}
