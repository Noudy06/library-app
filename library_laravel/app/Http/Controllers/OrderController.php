<?php

namespace App\Http\Controllers;

use App\Http\Requests\IndexOrderRequest;
use App\Http\Requests\StoreOrderRequest;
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
        $data = $request->validated();
        $userId = $request->user()->id;

        $hasOverdue = OrderItem::whereNull('returned_at')
            ->whereDate('return_date', '<', today())
            ->whereHas('order', fn($q) => $q->where('user_id', $userId)->where('status', 'received'))
            ->exists();

        if ($hasOverdue) {
            abort(422, __('messages.has_overdue_books'));
        }

        $order = DB::transaction(function () use ($data, $userId) {
            $books = Book::whereIn('id', collect($data['items'])->pluck('book_id'))
                ->get()
                ->keyBy('id');

            foreach ($data['items'] as $item) {
                $book = $books->get($item['book_id']) ?? abort(404, __('messages.book_not_found'));

                if ($book->quantity < $item['quantity']) {
                    abort(422, __('messages.not_enough_copies', ['book' => $book->{'name_' . app()->getLocale()}]));
                }
            }

            $order = Order::create([
                'user_id' => $userId,
                'location' => $data['location'],
                'payment_method' => $data['payment_method'],
            ]);
            $order->items()->createMany($data['items']);

            return $order;
        });

        return response()->json($order->fresh('items.book'), 201);
    }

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
            abort(403, __('messages.forbidden'));
        }

        return response()->json($order->load(['items.book', 'user']));
    }

    public function updateStatus(UpdateOrderStatusRequest $request, Order $order)
    {
        $newStatus = $request->validated()['status'];
        $flow = ['preparing' => 1, 'shipped' => 2, 'received' => 3];
        $message = null;

        DB::transaction(function () use ($order, $newStatus, $flow, &$message) {
            $order = Order::with('items')->lockForUpdate()->findOrFail($order->id);

            if ($order->status === 'cancelled') {
                abort(422, __('messages.order_cancelled'));
            }

            if ($flow[$newStatus] !== $flow[$order->status] + 1) {
                abort(422, __('messages.wrong_status_order'));
            }

            if ($newStatus === 'shipped') {
                $books = Book::whereIn('id', $order->items->pluck('book_id'))
                    ->orderBy('id')
                    ->lockForUpdate()
                    ->get()
                    ->keyBy('id');

                $short = $this->shortageDetails($order->items, $books);

                if (!empty($short)) {
                    $soldOut = collect($short)->contains(fn($s) => $s['available'] <= 0);

                    if ($soldOut) {
                        $order->update([
                            'status' => 'cancelled',
                            'cancel_reason' => 'out_of_stock',
                            'shortage_details' => $short,
                        ]);
                        $message = __('messages.cancelled_out_of_stock');
                    } else {
                        $order->update(['shortage_details' => $short]);
                        $message = __('messages.waiting_for_borrower');
                    }

                    return;
                }

                foreach ($order->items as $item) {
                    /** @var \App\Models\Book|null $book */
                    $book = $books->get($item->book_id);

                    if (!$book) {
                        continue;
                    }

                    $book->decrement('quantity', $item->quantity);
                }
            }

            $order->update(['status' => $newStatus, 'shortage_details' => null]);
        });

        return $this->orderResponse($order, $message);
    }

    public function cancel(Request $request, Order $order)
    {
        $user = $request->user();

        if ($user->role === 'borrower' && $order->user_id !== $user->id) {
            abort(403, __('messages.forbidden'));
        }

        DB::transaction(function () use ($order, $user) {
            $order = Order::lockForUpdate()->findOrFail($order->id);

            if ($order->status !== 'preparing') {
                abort(422, __('messages.cancel_only_preparing'));
            }

            $order->update([
                'status' => 'cancelled',
                'cancel_reason' => $user->role === 'borrower' ? 'borrower_cancelled' : 'librarian_cancelled',
            ]);
        });

        return response()->json($order->fresh('items.book'));
    }

    public function acceptAvailable(Request $request, Order $order)
    {
        abort_if($order->user_id !== $request->user()->id, 403, __('messages.forbidden'));

        $message = null;

        DB::transaction(function () use ($order, &$message) {
            $order = Order::with('items')->lockForUpdate()->findOrFail($order->id);

            if (!$order->awaiting_decision) {
                abort(422, __('messages.no_decision_needed'));
            }

            $books = Book::whereIn('id', $order->items->pluck('book_id'))
                ->orderBy('id')
                ->lockForUpdate()
                ->get()
                ->keyBy('id');

            $short = $this->shortageDetails($order->items, $books);

            if (collect($short)->contains(fn($s) => $s['available'] <= 0)) {
                $order->update([
                    'status' => 'cancelled',
                    'cancel_reason' => 'out_of_stock',
                    'shortage_details' => $short,
                ]);
                $message = __('messages.sold_out_before_accept');
                return;
            }

            foreach ($order->items as $item) {
                $available = $books[$item->book_id]->quantity;

                if ($item->quantity > $available) {
                    $item->update(['quantity' => $available]);
                }
            }

            $order->update(['shortage_details' => null]);
            $message = empty($short)
                ? __('messages.copies_available_again')
                : __('messages.copies_reduced');
        });

        return $this->orderResponse($order, $message);
    }

    public function updatePaymentStatus(UpdatePaymentStatusRequest $request, Order $order)
    {
        if ($order->status === 'cancelled') {
            abort(422, __('messages.order_cancelled'));
        }

        $order->update($request->validated());

        return response()->json($order->fresh());
    }

    public function requestReturn(Request $request, Order $order, OrderItem $item)
    {
        abort_if($order->user_id !== $request->user()->id, 403, __('messages.forbidden'));
        abort_if($item->order_id !== $order->id, 404, __('messages.not_found'));

        $updated = DB::transaction(function () use ($order, $item) {
            $order = Order::lockForUpdate()->findOrFail($order->id);
            $item = OrderItem::lockForUpdate()->findOrFail($item->id);

            if ($order->status !== 'received') {
                abort(422, __('messages.return_before_received'));
            }
            if ($item->returned_at) {
                abort(422, __('messages.already_returned'));
            }
            if ($item->return_requested_at) {
                abort(422, __('messages.return_already_requested'));
            }

            $item->update(['return_requested_at' => now()]);

            return $item->fresh('book');
        });

        return response()->json($updated);
    }

    public function returnRequests()
    {
        $items = OrderItem::with(['book', 'order.user'])
            ->whereNotNull('return_requested_at')
            ->whereNull('returned_at')
            ->whereHas('order', fn($q) => $q->where('status', 'received'))
            ->latest('return_requested_at')
            ->get();

        return response()->json($items);
    }

    public function returnItem(Order $order, OrderItem $item)
    {
        abort_if($item->order_id !== $order->id, 404, __('messages.not_found'));

        $updated = DB::transaction(function () use ($order, $item) {
            $order = Order::lockForUpdate()->findOrFail($order->id);
            $item = OrderItem::lockForUpdate()->findOrFail($item->id);

            if ($order->status !== 'received') {
                abort(422, __('messages.return_record_before_received'));
            }
            if ($item->returned_at) {
                abort(422, __('messages.already_returned'));
            }

            Book::whereKey($item->book_id)->lockForUpdate()->firstOrFail()
                ->increment('quantity', $item->quantity);

            $item->update(['returned_at' => now()]);

            return $item->fresh('book');
        });

        return response()->json($updated);
    }

    public function rejectReturn(Order $order, OrderItem $item)
    {
        abort_if($item->order_id !== $order->id, 404, __('messages.not_found'));

        $updated = DB::transaction(function () use ($item) {
            $item = OrderItem::lockForUpdate()->findOrFail($item->id);

            if (!$item->return_requested_at || $item->returned_at) {
                abort(422, __('messages.no_pending_return'));
            }

            $item->update(['return_requested_at' => null]);

            return $item->fresh('book');
        });

        return response()->json($updated);
    }

    private function shortageDetails($items, $books): array
    {
        return $items
            ->filter(fn($i) => $books[$i->book_id]->quantity < $i->quantity)
            ->map(fn($i) => [
                'book_id' => $i->book_id,
                'book_name_ar' => $books[$i->book_id]->name_ar,
                'book_name_en' => $books[$i->book_id]->name_en,
                'requested' => $i->quantity,
                'available' => $books[$i->book_id]->quantity,
            ])
            ->values()
            ->all();
    }

    private function orderResponse(Order $order, ?string $message)
    {
        $result = $order->fresh('items.book')->toArray();

        if ($message) {
            $result['message'] = $message;
        }

        return response()->json($result);
    }
}