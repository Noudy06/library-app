<?php

namespace App\Http\Controllers;

use App\Http\Requests\IndexOrderRequest;
use App\Http\Requests\StoreOrderRequest;
use App\Http\Requests\UpdateOrderItemQuantityRequest;
use App\Http\Requests\UpdateOrderStatusRequest;
use App\Http\Requests\UpdatePaymentStatusRequest;
use App\Models\Book;
use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class OrderController extends Controller
{
 
    public function store(StoreOrderRequest $request)
    {
        $data   = $request->validated();
        $userId = $request->user()->id;

        $hasOverdue = OrderItem::whereNull('returned_at')
            ->whereDate('return_date', '<', today())
            ->whereHas('order', fn ($q) => $q->where('user_id', $userId)->where('status', 'received'))
            ->exists();

        if ($hasOverdue) {
            abort(422, 'لديك كتب متأخرة عن موعد الإرجاع، يجب إرجاعها أولاً');
        }

        $order = DB::transaction(function () use ($data, $request) {
            $books = Book::whereIn('id', collect($data['items'])->pluck('book_id'))
                ->get()
                ->keyBy('id');

            foreach ($data['items'] as $item) {
                $book = $books->get($item['book_id']) ?? abort(404, 'الكتاب غير موجود');

                if ($book->quantity < $item['quantity']) {
                    abort(422, "الكمية المطلوبة غير متوفرة للكتاب: {$book->name_ar}");
                }
            }

            $order = Order::create([
                'user_id'        => $request->user()->id,
                'location'       => $data['location'],
                'payment_method' => $data['payment_method'],
            ]);
            $order->items()->createMany($data['items']);

            return $order;
        });

return response()->json($order->fresh('items.book'), 201);    }

    public function index(IndexOrderRequest $request)
    {
        $query = Order::with(['items.book', 'user']);

        if ($request->user()->role === 'borrower') {
            $query->where('user_id', $request->user()->id);
        } elseif ($request->filled('user_id')) {
            $query->where('user_id', $request->user_id);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        return response()->json($query->latest()->get());
    }


    public function show(Request $request, Order $order)
    {
        if ($request->user()->role === 'borrower' && $order->user_id !== $request->user()->id) {
            abort(403);
        }

        return response()->json($order->load(['items.book', 'user']));
    }

    public function updateStatus(UpdateOrderStatusRequest $request, Order $order)
    {
        $newStatus = $request->validated()['status'];
        $flow      = ['preparing' => 1, 'shipped' => 2, 'received' => 3];
        $message   = null;

        DB::transaction(function () use ($order, $newStatus, $flow, &$message) {
            $order = Order::with('items')->lockForUpdate()->findOrFail($order->id);

            if ($order->status === 'cancelled') {
                abort(422, 'الطلب ملغي');
            }

            if ($flow[$newStatus] !== $flow[$order->status] + 1) {
                abort(422, 'يجب اتباع ترتيب الحالات: preparing ← shipped ← received');
            }

            if ($newStatus === 'shipped') {
                $books = Book::whereIn('id', $order->items->pluck('book_id'))
                    ->orderBy('id')
                    ->lockForUpdate()
                    ->get()
                    ->keyBy('id');

              
                $soldOut = $order->items->first(fn ($i) => $books[$i->book_id]->quantity <= 0);
                if ($soldOut) {
                    $order->update(['status' => 'cancelled']);
                    $message = 'تم إلغاء الطلب تلقائياً لنفاد الكتاب: ' . $books[$soldOut->book_id]->name_ar;
                    return;
                }

                $short = $order->items->filter(fn ($i) => $books[$i->book_id]->quantity < $i->quantity);
                if ($short->isNotEmpty()) {
                    $details = $short->map(fn ($i) =>
                        "{$books[$i->book_id]->name_ar}: المطلوب {$i->quantity} والمتوفر {$books[$i->book_id]->quantity}"
                    )->implode('، ');

                    abort(422, "الكمية غير كافية ({$details}). ألغِ الطلب أو خفّض الكمية");
                }

                foreach ($order->items as $item) {
                    $books[$item->book_id]->decrement('quantity', $item->quantity);
                }
            }

            $order->update(['status' => $newStatus]);
        });

        $result = $order->fresh('items.book')->toArray();
        if ($message) {
            $result['message'] = $message;
        }

        return response()->json($result);
    }

    public function cancel(Order $order)
    {
        DB::transaction(function () use ($order) {
            $order = Order::lockForUpdate()->findOrFail($order->id);

            if ($order->status !== 'preparing') {
                abort(422, 'يمكن إلغاء الطلب فقط وهو قيد التحضير');
            }

            $order->update(['status' => 'cancelled']);
        });

        return response()->json($order->fresh('items.book'));
    }

    public function updateItemQuantity(UpdateOrderItemQuantityRequest $request, Order $order, OrderItem $item)
    {
        abort_if($item->order_id !== $order->id, 404);

        $updated = DB::transaction(function () use ($request, $order, $item) {
            $order = Order::lockForUpdate()->findOrFail($order->id);
            $item  = OrderItem::lockForUpdate()->findOrFail($item->id);

            if ($order->status !== 'preparing') {
                abort(422, 'يمكن تعديل الكمية فقط والطلب قيد التحضير');
            }

            $newQty = $request->validated()['quantity'];

            if ($newQty >= $item->quantity) {
                abort(422, 'يمكن تخفيض الكمية فقط');
            }

            $item->update(['quantity' => $newQty]);

            return $item->fresh('book');
        });

        return response()->json($updated);
    }

    public function updatePaymentStatus(UpdatePaymentStatusRequest $request, Order $order)
    {
        if ($order->status === 'cancelled') {
            abort(422, 'الطلب ملغي');
        }

        $order->update($request->validated());

        return response()->json($order->fresh());
    }

    public function returnItem(Order $order, OrderItem $item)
    {
        abort_if($item->order_id !== $order->id, 404);

        $updated = DB::transaction(function () use ($order, $item) {
            $order = Order::lockForUpdate()->findOrFail($order->id);
            $item  = OrderItem::lockForUpdate()->findOrFail($item->id);

            if ($order->status !== 'received') {
                abort(422, 'لا يمكن تسجيل الإرجاع قبل استلام الطلب');
            }
            if ($item->returned_at) {
                abort(422, 'تم إرجاع هذا الكتاب مسبقاً');
            }

            Book::whereKey($item->book_id)->lockForUpdate()->firstOrFail()
                ->increment('quantity', $item->quantity);

            $item->update(['returned_at' => now()]);

            return $item->fresh('book');
        });

        return response()->json($updated);
    }
}