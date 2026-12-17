import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// All 22 screens defined in the LocalFix Figma Make flow.
enum AppScreen {
  welcome,
  role,
  login,
  location,
  home,
  services,
  technicians,
  map,
  technician,
  booking,
  confirmed,
  bookings,
  review,
  safety,
  notifications,
  profile,
  profileDetail,
  techRegister,
  verification,
  techDashboard,
  requests,
  jobs,
}

enum UserRole { customer, tech }

enum BadgeTone { teal, green, amber, red, slate }

enum BookingStatus { upcoming, inProgress, completed, cancelled }

enum RequestStatus { pending, accepted, rejected }

class ServiceCategory {
  const ServiceCategory({
    this.id,
    required this.name,
    required this.symbol,
    required this.iconData,
    required this.bgColor,
    required this.fgColor,
    required this.nearbyCount,
    this.description = '',
    this.isPopular = false,
  });

  final String? id;
  final String name;
  final String symbol;
  final IconData iconData;
  final Color bgColor;
  final Color fgColor;
  final int nearbyCount;
  final String description;
  final bool isPopular;

  ServiceCategory copyWith({int? nearbyCount}) {
    return ServiceCategory(
      id: id,
      name: name,
      symbol: symbol,
      iconData: iconData,
      bgColor: bgColor,
      fgColor: fgColor,
      nearbyCount: nearbyCount ?? this.nearbyCount,
      description: description,
      isPopular: isPopular,
    );
  }
}

class Technician {
  const Technician({
    required this.id,
    this.profileId,
    required this.name,
    required this.job,
    this.categoryId,
    required this.experience,
    required this.rating,
    required this.reviewsCount,
    required this.distance,
    required this.distanceKm,
    required this.price,
    required this.startingPriceValue,
    required this.initials,
    required this.available,
    required this.latLng,
    required this.jobsDone,
    required this.onTimeRate,
    required this.about,
    required this.servicesOffered,
    required this.phone,
    this.city = 'Nellore',
    this.serviceLocations = const ['Nellore'],
    this.skills = const [],
    this.verificationStatus = 'approved',
    this.avatarUrl,
  });

  final String id;
  final String? profileId;
  final String name;
  final String job;
  final String? categoryId;
  final String experience;
  final String rating;
  final int reviewsCount;
  final String distance;
  final double distanceKm;
  final String price;
  final int startingPriceValue;
  final String initials;
  final bool available;
  final LatLng latLng;
  final int jobsDone;
  final String onTimeRate;
  final String about;
  final List<String> servicesOffered;
  final String phone;
  final String city;
  final List<String> serviceLocations;
  final List<String> skills;
  final String verificationStatus;
  final String? avatarUrl;

  Technician copyWith({
    bool? available,
    LatLng? latLng,
    String? distance,
    double? distanceKm,
    String? rating,
    int? reviewsCount,
    int? jobsDone,
    String? verificationStatus,
  }) {
    return Technician(
      id: id,
      profileId: profileId,
      name: name,
      job: job,
      categoryId: categoryId,
      experience: experience,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      distance: distance ?? this.distance,
      distanceKm: distanceKm ?? this.distanceKm,
      price: price,
      startingPriceValue: startingPriceValue,
      initials: initials,
      available: available ?? this.available,
      latLng: latLng ?? this.latLng,
      jobsDone: jobsDone ?? this.jobsDone,
      onTimeRate: onTimeRate,
      about: about,
      servicesOffered: servicesOffered,
      phone: phone,
      city: city,
      serviceLocations: serviceLocations,
      skills: skills,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      avatarUrl: avatarUrl,
    );
  }
}

class BookingItem {
  const BookingItem({
    required this.id,
    this.backendId,
    this.categoryId,
    required this.serviceName,
    required this.technicianId,
    required this.technicianName,
    required this.technicianJob,
    required this.technicianInitials,
    this.technicianPhone = '+91 98765 43210',
    required this.scheduleLabel,
    required this.address,
    required this.issueDescription,
    required this.estimateLabel,
    required this.status,
    this.rawStatus = 'pending',
    this.customerName = 'Customer',
    this.customerPhone = '+91 98765 43210',
  });

  final String id;
  final String? backendId;
  final String? categoryId;
  final String serviceName;
  final String technicianId;
  final String technicianName;
  final String technicianJob;
  final String technicianInitials;
  final String technicianPhone;
  final String scheduleLabel;
  final String address;
  final String issueDescription;
  final String estimateLabel;
  final BookingStatus status;
  final String rawStatus;
  final String customerName;
  final String customerPhone;

  BookingItem copyWith({
    BookingStatus? status,
    String? rawStatus,
    String? scheduleLabel,
  }) {
    return BookingItem(
      id: id,
      backendId: backendId,
      categoryId: categoryId,
      serviceName: serviceName,
      technicianId: technicianId,
      technicianName: technicianName,
      technicianJob: technicianJob,
      technicianInitials: technicianInitials,
      technicianPhone: technicianPhone,
      scheduleLabel: scheduleLabel ?? this.scheduleLabel,
      address: address,
      issueDescription: issueDescription,
      estimateLabel: estimateLabel,
      status: status ?? this.status,
      rawStatus: rawStatus ?? this.rawStatus,
      customerName: customerName,
      customerPhone: customerPhone,
    );
  }
}

class JobRequest {
  const JobRequest({
    required this.id,
    required this.bookingId,
    required this.title,
    required this.description,
    required this.customerName,
    this.customerPhone = '+91 98765 43210',
    required this.area,
    required this.address,
    required this.preferredTime,
    required this.createdAgo,
    required this.status,
    this.rawStatus = 'pending',
    this.photoCount = 2,
  });

  final String id;
  final String bookingId;
  final String title;
  final String description;
  final String customerName;
  final String customerPhone;
  final String area;
  final String address;
  final String preferredTime;
  final String createdAgo;
  final RequestStatus status;
  final String rawStatus;
  final int photoCount;

  JobRequest copyWith({RequestStatus? status, String? rawStatus}) {
    return JobRequest(
      id: id,
      bookingId: bookingId,
      title: title,
      description: description,
      customerName: customerName,
      customerPhone: customerPhone,
      area: area,
      address: address,
      preferredTime: preferredTime,
      createdAgo: createdAgo,
      status: status ?? this.status,
      rawStatus: rawStatus ?? this.rawStatus,
      photoCount: photoCount,
    );
  }
}

class SavedAddress {
  const SavedAddress({
    this.id,
    required this.label,
    required this.address,
    this.city = 'Nellore',
    this.pincode = '524003',
  });

  final String? id;
  final String label;
  final String address;
  final String city;
  final String pincode;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.tone,
    required this.forTech,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final BadgeTone tone;
  final bool forTech;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timeAgo: timeAgo,
      tone: tone,
      forTech: forTech,
      isRead: isRead ?? this.isRead,
    );
  }
}

class CustomerReview {
  const CustomerReview({
    required this.author,
    required this.technicianName,
    required this.serviceName,
    required this.rating,
    required this.dateLabel,
    required this.comment,
    this.tags = const [],
  });

  final String author;
  final String technicianName;
  final String serviceName;
  final int rating;
  final String dateLabel;
  final String comment;
  final List<String> tags;
}

class VerificationCheck {
  const VerificationCheck({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.tone,
    this.documentPath,
  });

  final String id;
  final String title;
  final String subtitle;
  final String statusLabel;
  final BadgeTone tone;
  final String? documentPath;

  VerificationCheck copyWith({
    String? statusLabel,
    BadgeTone? tone,
    String? documentPath,
  }) {
    return VerificationCheck(
      id: id,
      title: title,
      subtitle: subtitle,
      statusLabel: statusLabel ?? this.statusLabel,
      tone: tone ?? this.tone,
      documentPath: documentPath ?? this.documentPath,
    );
  }
}
