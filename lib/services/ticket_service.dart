import 'package:movie_app/models/movie_ticket.dart';

class TicketService {
  TicketService._();

  static final TicketService instance = TicketService._();

  final List<MovieTicket> _tickets = [];

  List<MovieTicket> getTickets() {
    final copied = List<MovieTicket>.from(_tickets);
    copied.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copied;
  }

  void addTicket(MovieTicket ticket) {
    _tickets.add(ticket);
  }

  void removeTicket(MovieTicket ticket) {
    _tickets.remove(ticket);
  }

  void clearAll() {
    _tickets.clear();
  }
}
