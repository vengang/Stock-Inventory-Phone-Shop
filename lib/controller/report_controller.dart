import 'package:get/get.dart';
import 'package:phone_shop/core/network/api_exception.dart';
import 'package:phone_shop/model/stock_report_model.dart';
import 'package:phone_shop/service/report_service.dart';

class ReportController extends GetxController {
  final ReportService _reportService;

  ReportController(this._reportService);

  final RxString period = 'daily'.obs; // daily | monthly | yearly
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rxn<StockReportModel> report = Rxn<StockReportModel>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchReport();
  }

  Future<void> selectPeriod(String nextPeriod) async {
    if (period.value == nextPeriod && report.value != null) return;
    period.value = nextPeriod;
    await fetchReport();
  }

  Future<void> selectDate(DateTime date) async {
    selectedDate.value = date;
    await fetchReport();
  }

  Future<void> previousPeriod() async {
    final current = selectedDate.value;
    if (period.value == 'daily') {
      selectedDate.value = current.subtract(const Duration(days: 1));
    } else if (period.value == 'monthly') {
      selectedDate.value = DateTime(current.year, current.month - 1, 1);
    } else {
      selectedDate.value = DateTime(current.year - 1, 1, 1);
    }
    await fetchReport();
  }

  Future<void> nextPeriod() async {
    final current = selectedDate.value;
    if (period.value == 'daily') {
      selectedDate.value = current.add(const Duration(days: 1));
    } else if (period.value == 'monthly') {
      selectedDate.value = DateTime(current.year, current.month + 1, 1);
    } else {
      selectedDate.value = DateTime(current.year + 1, 1, 1);
    }
    await fetchReport();
  }

  Future<void> fetchReport() async {
    isLoading.value = true;
    errorMessage.value = null;

    final current = selectedDate.value;
    final currentPeriod = period.value;

    try {
      final result = await _reportService.getStockReport(
        period: currentPeriod,
        date: currentPeriod == 'daily' ? current : null,
        month: currentPeriod == 'monthly' ? current.month : null,
        year: current.year,
      );
      report.value = result;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Failed to load stock report.';
    } finally {
      isLoading.value = false;
    }
  }
}
