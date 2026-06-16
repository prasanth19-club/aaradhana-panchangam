import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../models/time_slot_model.dart';
import '../../services/panchangam_api_service.dart';
import '../../widgets/app_bar_widget.dart';
import '../../widgets/bottom_nav_widget.dart';
import '../../widgets/section_card.dart';
import '../../widgets/slot_picker.dart';
import '../../widgets/temple_divider.dart';

class PanchangamScreen extends StatefulWidget {
  const PanchangamScreen({super.key});

  @override
  State<PanchangamScreen> createState() => _PanchangamScreenState();
}

class _PanchangamScreenState extends State<PanchangamScreen> {
  final PanchangamApiService _apiService = PanchangamApiService();

  int _navIndex = 0;
  bool _isLoading = false;
  String? _errorMessage;
  Panchangam? _panchangam;

  final DateTime _today = DateTime.now();
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  Map<int, List<Color>> _markers = {};
  List<TimeSlotModel> _slots = [];
  String? _selectedSlotId;

  int _latestPanchangamRequestId = 0;
  int _latestSlotRequestId = 0;

  @override
  void initState() {
    super.initState();
    _focusedDay = _today;
    _selectedDay = _today;
    _loadPanchangamData();
  }

  DateTime get _calendarFirstDay =>
      DateTime(_focusedDay.year, _focusedDay.month, 1);

  DateTime get _calendarLastDay =>
      DateTime(_focusedDay.year, _focusedDay.month + 1, 0);

  String get _currentMonthLabel =>
      _panchangam?.month ?? DateFormat('MMMM yyyy').format(_today);

  /// Determines if the error banner should be shown.
  /// Only shows if _errorMessage is not null and contains non-whitespace content.
  bool get _shouldShowErrorBanner {
    if (_errorMessage == null) {
      print(
          '[DEBUG] _shouldShowErrorBanner: _errorMessage is null, returning false');
      return false;
    }
    final trimmedMsg = _errorMessage!.trim();
    final shouldShow = trimmedMsg.isNotEmpty;
    print(
        '[DEBUG] _shouldShowErrorBanner: _errorMessage="$_errorMessage", trimmed="$trimmedMsg", shouldShow=$shouldShow');
    return shouldShow;
  }

  Future<void> _loadPanchangamData() async {
    final requestId = ++_latestPanchangamRequestId;
    print('[DEBUG] _loadPanchangamData: Starting (requestId=$requestId)...');
    if (requestId != _latestPanchangamRequestId) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _slots = [];
      _selectedSlotId = null;
    });
    print(
        '[DEBUG] _loadPanchangamData: Initial state set, _errorMessage = null');

    try {
      print('[DEBUG] _loadPanchangamData: Fetching panchangam data...');
      final panchangam = await _apiService.fetchPanchangam();
      print(
          '[DEBUG] _loadPanchangamData: Panchangam data fetched successfully');
      final markerMap = _buildMarkers(panchangam.specialDays);

      if (requestId == _latestPanchangamRequestId && mounted) {
        setState(() {
          _panchangam = panchangam;
          _markers = markerMap;
          _errorMessage = null;
        });
        print(
            '[DEBUG] _loadPanchangamData: Panchangam state updated, _errorMessage explicitly set to null');
      }

      print('[DEBUG] _loadPanchangamData: Loading slots for $_selectedDay...');
      await _loadSlotsForDate(_selectedDay);
      if (requestId == _latestPanchangamRequestId) {
        print('[DEBUG] _loadPanchangamData: Slots loaded successfully');
      } else {
        print(
            '[DEBUG] _loadPanchangamData: Skipping stale slots-loaded success log (requestId=$requestId)');
      }
    } catch (error) {
      final errorMsg = _parseError(error);
      print('[ERROR] _loadPanchangamData: Exception caught: $error');
      print('[ERROR] _loadPanchangamData: Parsed error message: "$errorMsg"');
      if (requestId == _latestPanchangamRequestId && mounted) {
        setState(() {
          _errorMessage = errorMsg;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          // Ensure _errorMessage is not left in an invalid state
          print(
              '[DEBUG] _loadPanchangamData: Loading complete. Current _errorMessage = "$_errorMessage"');
        });
      }
    }
  }

  Future<void> _loadSlotsForDate(DateTime date) async {
    final requestId = ++_latestSlotRequestId;
    final dateString = DateFormat('yyyy-MM-dd').format(date);
    print(
        '[DEBUG] _loadSlotsForDate: Starting for date: $dateString (requestId=$requestId)');
    if (requestId != _latestSlotRequestId) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _slots = [];
      _selectedSlotId = null;
    });
    print('[DEBUG] _loadSlotsForDate: Initial state set, _errorMessage = null');

    try {
      print('[DEBUG] _loadSlotsForDate: Fetching slots for $dateString...');
      final rawSlots = await _apiService.fetchSlots(date: dateString);
      print(
          '[DEBUG] _loadSlotsForDate: Slots API returned ${rawSlots.length} slots');
      final slots = rawSlots.map(_mapApiSlotToTimeSlotModel).toList();
      print(
          '[DEBUG] _loadSlotsForDate: Mapped ${slots.length} slots successfully');

      if (requestId == _latestSlotRequestId && mounted) {
        setState(() {
          _slots = slots;
          _errorMessage = null;
        });
        print(
            '[DEBUG] _loadSlotsForDate: Slots state updated, _errorMessage explicitly set to null');
      }
    } catch (error) {
      final errorMsg = _parseError(error);
      print('[ERROR] _loadSlotsForDate: Exception caught: $error');
      print('[ERROR] _loadSlotsForDate: Parsed error message: "$errorMsg"');
      if (requestId == _latestSlotRequestId && mounted) {
        setState(() {
          _errorMessage = errorMsg;
        });
        print(
            '[ERROR] _loadSlotsForDate: Error state set to: "$_errorMessage"');
      } else {
        print(
            '[DEBUG] _loadSlotsForDate: Ignored stale error from requestId=$requestId, latestSlotRequestId=$_latestSlotRequestId');
      }
    } finally {
      if (requestId == _latestSlotRequestId && mounted) {
        setState(() {
          _isLoading = false;
          print(
              '[DEBUG] _loadSlotsForDate: Loading complete. Current _errorMessage = "$_errorMessage"');
        });
      } else {
        print(
            '[DEBUG] _loadSlotsForDate: Skipping stale finally for requestId=$requestId, latestSlotRequestId=$_latestSlotRequestId');
      }
    }
  }

  TimeSlotModel _mapApiSlotToTimeSlotModel(Slot slot) {
    final normalizedStatus = slot.status.toLowerCase();
    final isFull = normalizedStatus == 'full';
    final isSelected = normalizedStatus == 'selected';

    return TimeSlotModel(
      id: slot.id.toString(),
      time: slot.time,
      availabilityLabel: isFull ? 'Full' : '${slot.availableSeats} spots left',
      status: isSelected
          ? SlotStatus.selected
          : isFull
              ? SlotStatus.disabled
              : SlotStatus.available,
    );
  }

  String _parseError(Object error) {
    if (error is HttpException) {
      final msg = error.message;
      print('[DEBUG] _parseError: HttpException message: "${msg}"');
      return msg;
    }
    const fallbackMsg =
        'Unable to load data. Please check your connection and try again.';
    print(
        '[DEBUG] _parseError: Non-HttpException error type: ${error.runtimeType}');
    print('[DEBUG] _parseError: Full error details: $error');
    return fallbackMsg;
  }

  Map<int, List<Color>> _buildMarkers(List<SpecialDay> specialDays) {
    final result = <int, List<Color>>{};

    for (final specialDay in specialDays) {
      final date = DateTime.tryParse(specialDay.date);
      if (date == null) continue;

      final dayMarkers = result.putIfAbsent(date.day, () => []);
      switch (specialDay.type.toLowerCase()) {
        case 'auspicious':
          dayMarkers.add(AppColors.auspiciousOrange);
          break;
        case 'rahukalam':
          dayMarkers.add(AppColors.rahukalamRed);
          break;
        case 'ekadasi':
          dayMarkers.add(AppColors.ekadasiPurple);
          break;
        default:
          break;
      }
    }

    return result;
  }

  void _onSlotTap(TimeSlotModel slot) {
    if (slot.status == SlotStatus.disabled) return;
    setState(() {
      _selectedSlotId = slot.id;
    });
  }

  String get _selectedTimeLabel {
    if (_selectedSlotId == null) return '';
    final selectedSlot = _slots
        .where((slot) => slot.id == _selectedSlotId)
        .toList(growable: false);
    return selectedSlot.isEmpty ? '' : selectedSlot.first.time;
  }

  void _onSelectPressed() {
    if (_selectedSlotId == null) return;
    // Booking Review feature removed — navigation disabled.
    // Constructing BookingModel is still available for other uses, but
    // navigation to the review screen has been removed per feature removal.
    print(
        '[INFO] Booking Review navigation suppressed; booking prepared for: ${_selectedTimeLabel} on ${_selectedDay}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AaradhanaAppBar(),
      bottomNavigationBar: AaradhanaBottomNav(
        selectedIndex: _navIndex,
        onDestinationSelected: (index) => setState(() => _navIndex = index),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.darkBrown,
                  size: 22,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Panchangam',
                  style: AppTextStyles.screenTitle,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'AUSPICIOUS CALENDAR • ${_currentMonthLabel.toUpperCase()}',
                  style: AppTextStyles.screenSubtitle,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              if (_isLoading) ...[
                const SizedBox(
                  height: 120,
                  child: Center(child: CircularProgressIndicator()),
                ),
                const SizedBox(height: 12),
              ],
              if (_shouldShowErrorBanner) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.rahukalamRed.withValues(alpha: 26),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.rahukalamRed),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _errorMessage!,
                        style: AppTextStyles.errorText,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: _loadPanchangamData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.templeOrange,
                            elevation: 0,
                          ),
                          child: const Text('Retry'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _buildCalendarCard(),
              const SizedBox(height: 12),
              _buildLegend(),
              const TempleDivider(),
              const SizedBox(height: 4),
              Text('Select Time Slot', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 16),
              _buildSlotGrid(),
              const SizedBox(height: 24),
              _buildSelectButton(),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'Prasadam included with this slot',
                  style: AppTextStyles.noteText,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarCard() {
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      child: Column(
        children: [
          Text(_currentMonthLabel, style: AppTextStyles.monthTitle),
          const SizedBox(height: 8),
          TableCalendar(
            firstDay: _calendarFirstDay,
            lastDay: _calendarLastDay,
            focusedDay: _focusedDay,
            currentDay: _today,
            headerVisible: false,
            daysOfWeekHeight: 28,
            rowHeight: 52,
            startingDayOfWeek: StartingDayOfWeek.sunday,
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              _loadSlotsForDate(selectedDay);
            },
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: AppTextStyles.weekdayLabel,
              weekendStyle: AppTextStyles.weekdayLabel,
            ),
            calendarStyle: const CalendarStyle(
              outsideDaysVisible: false,
              cellMargin: EdgeInsets.all(2),
            ),
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) =>
                  _buildDayCell(day, isSelected: false),
              todayBuilder: (context, day, focusedDay) =>
                  _buildDayCell(day, isSelected: false, isToday: true),
              selectedBuilder: (context, day, focusedDay) =>
                  _buildDayCell(day, isSelected: true),
              outsideBuilder: (context, day, focusedDay) =>
                  const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(
    DateTime day, {
    required bool isSelected,
    bool isToday = false,
  }) {
    final markers = _markers[day.day] ?? const [];

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.templeOrange : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${day.day}',
            style: isSelected
                ? AppTextStyles.calendarDaySelected
                : AppTextStyles.calendarDay,
          ),
          const SizedBox(height: 2),
          if (isSelected && isSameDay(day, _today))
            Text(
              'TODAY',
              style: AppTextStyles.todayLabel.copyWith(color: Colors.white),
            )
          else if (isToday)
            Text('TODAY', style: AppTextStyles.todayLabel)
          else if (markers.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: markers
                  .map(
                    (color) => Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? Colors.white : color,
                      ),
                    ),
                  )
                  .toList(),
            )
          else
            const SizedBox(height: 5),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 6,
        children: [
          _legendItem(AppColors.auspiciousOrange, 'Auspicious'),
          _legendItem(AppColors.rahukalamRed, 'Rahukalam'),
          _legendItem(AppColors.ekadasiPurple, 'Ekadasi'),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.legendLabel),
      ],
    );
  }

  Widget _buildSlotGrid() {
    return SlotPicker(
      slots: _slots,
      selectedSlotId: _selectedSlotId,
      onSlotSelected: _onSlotTap,
    );
  }

  Widget _buildSelectButton() {
    final enabled = _selectedSlotId != null;
    return Center(
      child: SizedBox(
        width: 160,
        height: 46,
        child: ElevatedButton(
          onPressed: enabled ? _onSelectPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.templeOrange,
            disabledBackgroundColor: AppColors.templeOrange.withValues(
              alpha: 0.4,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 0,
          ),
          child: Text('Select', style: AppTextStyles.buttonText),
        ),
      ),
    );
  }
}
