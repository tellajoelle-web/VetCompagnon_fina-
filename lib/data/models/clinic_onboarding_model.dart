class ClinicOnboardingRequest {
  final String clinicName;
  final String address;
  final String country;
  final String? phone;
  final double? gpsLat;
  final double? gpsLng;
  final List<String>? openingHours;

  ClinicOnboardingRequest({
    required this.clinicName,
    required this.address,
    required this.country,
    this.phone,
    this.gpsLat,
    this.gpsLng,
    this.openingHours,
  });

  Map<String, dynamic> toJson() => {
        'clinic_name': clinicName,
        'address': address,
        'country': country,
        if (phone != null) 'phone': phone,
        if (gpsLat != null) 'gps_lat': gpsLat,
        if (gpsLng != null) 'gps_lng': gpsLng,
        if (openingHours != null) 'opening_hours': openingHours,
      };
}

class SupplierOnboardingRequest {
  final String companyName;
  final String? description;
  final String country;
  final String? address;
  final String? coverageRegion;
  final String? phone;

  SupplierOnboardingRequest({
    required this.companyName,
    required this.country,
    this.description,
    this.address,
    this.coverageRegion,
    this.phone,
  });

  Map<String, dynamic> toJson() => {
        'company_name': companyName,
        'country': country,
        if (description != null) 'description': description,
        if (address != null) 'address': address,
        if (coverageRegion != null) 'coverage_region': coverageRegion,
        if (phone != null) 'phone': phone,
      };
}
