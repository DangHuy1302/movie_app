import 'package:flutter/material.dart';
import 'package:movie_app/models/movie_ticket.dart';
import 'package:movie_app/services/ticket_service.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  List<MovieTicket> _tickets = const [];

  @override
  void initState() {
    super.initState();
    _reloadTickets();
  }

  void _reloadTickets() {
    setState(() {
      _tickets = TicketService.instance.getTickets();
    });
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  Future<void> _clearAllTickets() async {
    final shouldDeleteAll = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa tất cả vé?'),
          content: const Text('Bạn có chắc muốn xóa toàn bộ vé đã đặt không?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa tất cả'),
            ),
          ],
        );
      },
    );

    if (shouldDeleteAll != true) {
      return;
    }

    TicketService.instance.clearAll();
    _reloadTickets();
  }

  Future<void> _deleteOneTicket(MovieTicket ticket) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa vé này?'),
          content: Text('Bạn có chắc muốn xóa vé phim "${ticket.movieTitle}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    TicketService.instance.removeTicket(ticket);
    _reloadTickets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vé của tôi'),
        actions: [
          if (_tickets.isNotEmpty)
            IconButton(
              tooltip: 'Xóa tất cả vé',
              onPressed: _clearAllTickets,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: _tickets.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.confirmation_num_outlined, size: 48),
                  SizedBox(height: 12),
                  Text('Bạn chưa đặt vé nào.'),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _tickets.length,
              itemBuilder: (context, index) {
                final ticket = _tickets[index];
                final showDate = _formatDate(ticket.showDate);

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: SizedBox(
                      width: 48,
                      height: 72,
                      child: ticket.posterUrl.isEmpty
                          ? const ColoredBox(
                              color: Colors.black12,
                              child: Icon(Icons.movie),
                            )
                          : Image.network(
                              ticket.posterUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const ColoredBox(
                                  color: Colors.black12,
                                  child: Icon(Icons.broken_image),
                                );
                              },
                            ),
                    ),
                    title: Text(
                      ticket.movieTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text('Ngày: $showDate\nGiờ: ${ticket.showTime}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'Xóa vé',
                      onPressed: () => _deleteOneTicket(ticket),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
