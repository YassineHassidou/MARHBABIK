import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:marhababik360/models/service_model.dart';

class ServiceProvider with ChangeNotifier {
  List<ServiceModel> _services = [];
  bool _isLoading = false;
  String _selectedCategory = 'All';

  List<ServiceModel> get services => _selectedCategory == 'All'
      ? _services
      : _services.where((s) => s.category == _selectedCategory).toList();

  List<ServiceModel> get allServices => _services;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;

  ServiceProvider() {
    _loadServices();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> _loadServices() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final servicesJson = prefs.getString('services');
      if (servicesJson != null) {
        final List<dynamic> decoded = jsonDecode(servicesJson);
        _services = decoded.map((json) => ServiceModel.fromJson(json)).toList();
      } else {
        _services = _getMockServices();
        await _saveServices();
      }
    } catch (e) {
      debugPrint('Error loading services: $e');
      _services = _getMockServices();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveServices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final servicesJson = jsonEncode(_services.map((s) => s.toJson()).toList());
      await prefs.setString('services', servicesJson);
    } catch (e) {
      debugPrint('Error saving services: $e');
    }
  }

  List<ServiceModel> _getMockServices() => [
    ServiceModel(
      id: '1',
      title: 'Professional Haircut',
      category: 'Barber',
      description: 'Get a fresh, stylish haircut from experienced barbers. We specialize in modern cuts, fades, and classic styles.',
      price: '\$25',
      images: ['https://picsum.photos/400/300?random=1'],
      location: 'Downtown, 123 Main St',
      workerId: '2',
      workerName: 'Sarah Barber',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    ServiceModel(
      id: '2',
      title: 'Women\'s Styling',
      category: 'Women Barber',
      description: 'Premium hair styling services for women. Including cuts, coloring, highlights, and special occasion styling.',
      price: '\$45',
      images: ['https://picsum.photos/400/300?random=2'],
      location: 'City Center, 456 Oak Ave',
      workerId: '2',
      workerName: 'Sarah Barber',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    ServiceModel(
      id: '3',
      title: 'Makeup Services',
      category: 'Cosmetics',
      description: 'Professional makeup application for any occasion - weddings, parties, photoshoots, or everyday glam.',
      price: '\$60',
      images: ['https://picsum.photos/400/300?random=3'],
      location: 'Beauty Plaza, 789 Elm St',
      workerId: '2',
      workerName: 'Sarah Barber',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    ServiceModel(
      id: '4',
      title: 'Fresh Burgers',
      category: 'Mini Fast Food',
      description: 'Delicious handmade burgers with fresh ingredients. Choose from beef, chicken, or veggie options.',
      price: '\$12',
      images: ['https://picsum.photos/400/300?random=4'],
      location: 'Food Court, 321 Pine St',
      workerId: '2',
      workerName: 'Sarah Barber',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    ServiceModel(
      id: '5',
      title: 'Fashion Accessories',
      category: 'Mini eCommerce Store',
      description: 'Trendy fashion accessories including jewelry, bags, scarves, and more. Unique pieces at affordable prices.',
      price: '\$20-\$100',
      images: ['https://picsum.photos/400/300?random=5'],
      location: 'Shopping Center, 555 Market St',
      workerId: '2',
      workerName: 'Sarah Barber',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    ServiceModel(
      id: '6',
      title: 'Electronics Trading',
      category: 'Buyer/Seller',
      description: 'Buy and sell electronics - smartphones, laptops, tablets, and accessories. Fair prices and quick service.',
      price: 'Varies',
      images: ['https://picsum.photos/400/300?random=6'],
      location: 'Tech Hub, 888 Tech Blvd',
      workerId: '2',
      workerName: 'Sarah Barber',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  Future<bool> addService(ServiceModel service) async {
    try {
      _services.add(service);
      await _saveServices();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding service: $e');
      return false;
    }
  }

  Future<bool> updateService(ServiceModel service) async {
    try {
      final index = _services.indexWhere((s) => s.id == service.id);
      if (index != -1) {
        _services[index] = service;
        await _saveServices();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating service: $e');
      return false;
    }
  }

  Future<bool> deleteService(String serviceId) async {
    try {
      _services.removeWhere((s) => s.id == serviceId);
      await _saveServices();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting service: $e');
      return false;
    }
  }

  List<ServiceModel> getServicesByWorkerId(String workerId) => _services.where((s) => s.workerId == workerId).toList();

  ServiceModel? getServiceById(String id) {
    try {
      return _services.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }
}
