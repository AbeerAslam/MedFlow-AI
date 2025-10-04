import 'package:flutter/material.dart';
import '../../models/appointment_chat_message.dart';
import '../../models/doctor_recommendation.dart';
import '../../models/patient_info.dart';
import '../../models/time_slot.dart';
import '../../services/appointment_chat_service.dart';
import '../../widgets/chat_widgets/chat_header.dart';
import '../../widgets/chat_widgets/chat_input_field.dart';
import '../../widgets/chat_widgets/chat_message_bubble.dart';

class AppointmentChatbotInterface extends StatefulWidget {
  const AppointmentChatbotInterface({super.key});

  @override
  State<AppointmentChatbotInterface> createState() => _AppointmentChatbotInterfaceState();
}

class _AppointmentChatbotInterfaceState extends State<AppointmentChatbotInterface> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _chatService = AppointmentChatService();

  List<AppointmentChatMessage> _messages = [];
  PatientInfo? _patientInfo;
  bool _isTyping = false;
  bool _showSlotsDialog = false;
  bool _isBooking = false;
  DoctorRecommendation? _selectedDoctor;
  List<TimeSlot> _timeSlots = [];

  @override
  void initState() {
    super.initState();
    _addBotMessage("Hello! I'm your AI medical assistant. Please tell me what brings you here today.");
  }

  void _addBotMessage(String text, {List<DoctorRecommendation>? recs}) {
    setState(() {
      _messages.add(AppointmentChatMessage(
        text: text,
        isUser: false,
        timestamp: DateTime.now(),
        doctorRecommendations: recs,
      ));
    });
    _scrollToBottom();
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add(AppointmentChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 60,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _handleSendMessage() async {
    final input = _controller.text.trim();
    if (input.isEmpty) return;

    _controller.clear();
    _addUserMessage(input);
    setState(() => _isTyping = true);

    try {
      final res = await _chatService.sendMessage(input, _messages);

      setState(() {
        _patientInfo = res['patientInfo'];
        _selectedDoctor = null;
      });

      _addBotMessage(
        res['message'],
        recs: res['doctorRecommendations'],
      );
    } catch (e) {
      _addBotMessage("Sorry, something went wrong. Please try again.");
    } finally {
      setState(() => _isTyping = false);
    }
  }

  Future<void> _handleGetTimeSlots(DoctorRecommendation doctor) async {
    setState(() {
      _selectedDoctor = doctor;
      _showSlotsDialog = true;
      _timeSlots = [];
    });

    try {
      final slots = await _chatService.getAvailability(doctor.id);
      setState(() => _timeSlots = slots);
    } catch (_) {
      _addBotMessage("Couldn't get time slots. Try again later.");
    }
  }

  Future<void> _handleBook(TimeSlot slot) async {
    if (_selectedDoctor == null || _patientInfo == null) return;

    setState(() => _isBooking = true);
    try {
      await _chatService.bookAppointment(
        patientId: _patientInfo!.id,
        doctorId: _selectedDoctor!.id,
        date: slot.date,
        time: slot.startTime,
        condition: _patientInfo!.symptoms, // if you want to send the condition
      );

      _addBotMessage(
        "Booked appointment with ${_selectedDoctor!.name} on ${slot
            .date} at ${slot
            .startTime}. You'll receive a confirmation shortly.",
      );
      setState(() {
        _showSlotsDialog = false;
        _selectedDoctor = null;
        _timeSlots = [];
      });
    } catch (_) {
      _addBotMessage("Failed to book. Try again.");
    } finally {
      setState(() => _isBooking = false);
    }
  }

  Future<void> _handleClearChat() async {
    await _chatService.clearSession();
    setState(() {
      _messages = [];
      _patientInfo = null;
      _selectedDoctor = null;
      _timeSlots = [];
      _showSlotsDialog = false;
    });

    _addBotMessage("Hello! I'm your AI medical assistant. Please tell me what brings you here today.");
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          ChatHeader(
            title: "🧠 Appointment AI Assistant",
            onClear: _handleClearChat,
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isTyping && index == _messages.length) {
                  return const ListTile(
                    leading: CircleAvatar(child: Icon(Icons.smart_toy)),
                    title: Text("Typing..."),
                  );
                }

                final msg = _messages[index];

                return Column(
                  crossAxisAlignment: msg.isUser
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    ChatMessageBubble(
                      text: msg.text,
                      isUser: msg.isUser,
                      timestamp: msg.timestamp,
                    ),
                    if (msg.doctorRecommendations != null)
                      ...msg.doctorRecommendations!.map((doc) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
                        child: Card(
                          color: Colors.grey[850],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            title: Text(doc.name, style: const TextStyle(color: Colors.white)),
                            subtitle: Text(doc.specialization, style: const TextStyle(color: Colors.white70)),
                            trailing: ElevatedButton(
                              onPressed: () => _handleGetTimeSlots(doc),
                              child: const Text("Book"),
                            ),
                          ),
                        ),
                      )),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 3, thickness: 2, color: Colors.white12),
          ChatInputField(
            controller: _controller,
            hintText: "Tell me about your symptoms...",
            isSending: _isTyping,
            onSend: _handleSendMessage,
          ),
          if (_showSlotsDialog && _selectedDoctor != null)
            AlertDialog(
              title: Text("Available Slots - ${_selectedDoctor!.name}"),
              content: _timeSlots.isEmpty
                  ? const Text("No slots found")
                  : SingleChildScrollView( // ⬅️ FIXED
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _timeSlots.map((slot) => ListTile(
                    title: Text("${slot.date} - ${slot.startTime}"),
                    trailing: ElevatedButton(
                      onPressed: _isBooking ? null : () => _handleBook(slot),
                      child: Text(_isBooking ? "Booking..." : "Book"),
                    ),
                  )).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _showSlotsDialog = false),
                  child: const Text("Close"),
                ),
              ],
            ),

        ],
      ),
    );
  }
}
