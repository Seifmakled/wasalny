import 'package:flutter/material.dart';

class Place {
  const Place({
    required this.name,
    required this.address,
    this.icon = Icons.location_on_outlined,
    this.isSaved = false,
    this.distanceKm = 4.2,
  });

  final String name;
  final String address;
  final IconData icon;
  final bool isSaved;
  final double distanceKm;
}

const kRecentPlaces = [
  Place(
    name: 'Cairo Festival City Mall',
    address: 'Ring Road, New Cairo',
    icon: Icons.history,
    distanceKm: 12.4,
  ),
  Place(
    name: 'Cairo International Airport',
    address: 'Terminal 3, Heliopolis',
    icon: Icons.history,
    distanceKm: 18.9,
  ),
  Place(
    name: 'Tahrir Square',
    address: 'Downtown, Cairo',
    icon: Icons.history,
    distanceKm: 6.1,
  ),
];

const kSavedPlaces = [
  Place(
    name: 'Home',
    address: 'Street 9, Maadi',
    icon: Icons.home_outlined,
    isSaved: true,
    distanceKm: 7.8,
  ),
  Place(
    name: 'Work',
    address: 'Smart Village, Giza',
    icon: Icons.work_outline,
    isSaved: true,
    distanceKm: 24.3,
  ),
];

const kSearchPlaces = [
  ...kSavedPlaces,
  ...kRecentPlaces,
  Place(name: 'Zamalek', address: '26th of July St, Gezira', distanceKm: 5.2),
  Place(name: 'Khan el-Khalili', address: 'El-Gamaleya, Old Cairo', distanceKm: 8.7),
  Place(name: 'Mall of Egypt', address: 'Wahat Road, 6th of October', distanceKm: 27.5),
  Place(name: 'Grand Egyptian Museum', address: 'Alexandria Desert Rd, Giza', distanceKm: 21.0),
  Place(name: 'City Stars Mall', address: 'Omar Ibn El-Khattab, Nasr City', distanceKm: 10.3),
  Place(name: 'American University in Cairo', address: 'AUC Avenue, New Cairo', distanceKm: 14.6),
];

class RideOption {
  const RideOption({
    required this.name,
    required this.description,
    required this.seats,
    required this.etaMin,
    required this.price,
    this.oldPrice,
    required this.icon,
    this.tag,
  });

  final String name;
  final String description;
  final int seats;
  final int etaMin;
  final double price;
  final double? oldPrice;
  final IconData icon;
  final String? tag;
}

const kRideOptions = [
  RideOption(
    name: 'Wasalny X',
    description: 'Affordable rides, all to yourself',
    seats: 4,
    etaMin: 3,
    price: 87.50,
    oldPrice: 102.0,
    icon: Icons.directions_car_filled,
    tag: 'Faster',
  ),
  RideOption(
    name: 'Comfort',
    description: 'Newer cars with extra legroom',
    seats: 4,
    etaMin: 5,
    price: 118.00,
    icon: Icons.directions_car_filled_outlined,
  ),
  RideOption(
    name: 'Wasalny XL',
    description: 'Affordable rides for groups up to 6',
    seats: 6,
    etaMin: 8,
    price: 142.25,
    icon: Icons.airport_shuttle,
  ),
  RideOption(
    name: 'Scooter',
    description: 'Zip through traffic, helmet included',
    seats: 1,
    etaMin: 2,
    price: 41.75,
    icon: Icons.two_wheeler,
    tag: 'Cheaper',
  ),
  RideOption(
    name: 'Taxi',
    description: 'The classic white Cairo cab',
    seats: 4,
    etaMin: 6,
    price: 95.00,
    icon: Icons.local_taxi,
  ),
];

class Driver {
  const Driver({
    required this.name,
    required this.rating,
    required this.trips,
    required this.car,
    required this.plate,
    required this.pin,
  });

  final String name;
  final double rating;
  final int trips;
  final String car;
  final String plate;
  final String pin;
}

const kDriver = Driver(
  name: 'Mohamed Hassan',
  rating: 4.93,
  trips: 2841,
  car: 'Black Toyota Corolla',
  plate: 'CAI 4729',
  pin: '4729',
);

class TripRecord {
  const TripRecord({
    required this.destination,
    required this.date,
    required this.price,
    required this.mapSeed,
    this.canceled = false,
  });

  final String destination;
  final String date;
  final double price;
  final int mapSeed;
  final bool canceled;
}

const kPastTrips = [
  TripRecord(
    destination: 'Cairo Festival City Mall',
    date: 'Jun 8 · 7:42 PM',
    price: 96.50,
    mapSeed: 11,
  ),
  TripRecord(
    destination: 'Cairo International Airport',
    date: 'Jun 5 · 4:10 AM',
    price: 214.00,
    mapSeed: 23,
  ),
  TripRecord(
    destination: 'Zamalek',
    date: 'Jun 1 · 9:18 PM',
    price: 74.25,
    mapSeed: 37,
  ),
  TripRecord(
    destination: 'Smart Village, Giza',
    date: 'May 28 · 8:05 AM',
    price: 0,
    mapSeed: 51,
    canceled: true,
  ),
  TripRecord(
    destination: 'Khan el-Khalili',
    date: 'May 24 · 6:31 PM',
    price: 88.00,
    mapSeed: 67,
  ),
];

String egp(double v) => 'EGP ${v.toStringAsFixed(2)}';
