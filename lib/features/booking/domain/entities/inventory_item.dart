import 'package:flutter/material.dart';

class InventoryItem {
  final String id;
  final String category;
  final String name;
  final double basePrice;
  final double packingPrice;
  final double volumeCft;
  final double weightKg;
  final double laborFactor;
  final bool isFragile;
  final bool dismantlingRequired;
  final IconData icon;
  int quantity;

  InventoryItem({
    required this.id,
    required this.category,
    required this.name,
    required this.basePrice,
    required this.icon,
    this.packingPrice = 0,
    this.volumeCft = 10,
    this.weightKg = 5,
    this.laborFactor = 1.0,
    this.isFragile = false,
    this.dismantlingRequired = false,
    this.quantity = 0,
  });
}

final List<InventoryItem> masterInventory = [
  // Bedroom
  InventoryItem(id: 'b1', category: 'Bedroom', name: 'Single Bed', icon: Icons.bed_rounded, basePrice: 2500, packingPrice: 500, volumeCft: 45, laborFactor: 1.5, dismantlingRequired: true),
  InventoryItem(id: 'b2', category: 'Bedroom', name: 'Double Bed', icon: Icons.king_bed_rounded, basePrice: 4000, packingPrice: 800, volumeCft: 75, laborFactor: 2.0, dismantlingRequired: true),
  InventoryItem(id: 'b3', category: 'Bedroom', name: 'Mattress', icon: Icons.single_bed_rounded, basePrice: 1000, packingPrice: 300, volumeCft: 35),
  InventoryItem(id: 'b4', category: 'Bedroom', name: 'Wardrobe Small', icon: Icons.door_sliding_rounded, basePrice: 3000, packingPrice: 600, volumeCft: 60, laborFactor: 2.5, dismantlingRequired: true),
  InventoryItem(id: 'b5', category: 'Bedroom', name: 'Wardrobe Large', icon: Icons.door_sliding_rounded, basePrice: 5000, packingPrice: 1000, volumeCft: 120, laborFactor: 4.0, dismantlingRequired: true),
  InventoryItem(id: 'b6', category: 'Bedroom', name: 'Dressing Table', icon: Icons.table_restaurant_rounded, basePrice: 2500, packingPrice: 500, volumeCft: 40, laborFactor: 1.8),
  InventoryItem(id: 'b7', category: 'Bedroom', name: 'Side Table', icon: Icons.table_bar_rounded, basePrice: 700, packingPrice: 150, volumeCft: 10),

  // Living Room
  InventoryItem(id: 'l1', category: 'Living Room', name: '1-Seater Sofa', icon: Icons.chair_rounded, basePrice: 1200, packingPrice: 400, volumeCft: 25),
  InventoryItem(id: 'l2', category: 'Living Room', name: '2-Seater Sofa', icon: Icons.chair_rounded, basePrice: 2200, packingPrice: 700, volumeCft: 50),
  InventoryItem(id: 'l3', category: 'Living Room', name: '3-Seater Sofa', icon: Icons.chair_rounded, basePrice: 3500, packingPrice: 1000, volumeCft: 75),
  InventoryItem(id: 'l4', category: 'Living Room', name: 'L-Shape Sofa', icon: Icons.chair_rounded, basePrice: 7000, packingPrice: 2000, volumeCft: 150, laborFactor: 3.5, dismantlingRequired: true),
  InventoryItem(id: 'l5', category: 'Living Room', name: 'Center Table', icon: Icons.table_restaurant_rounded, basePrice: 1200, packingPrice: 300, volumeCft: 15),
  InventoryItem(id: 'l6', category: 'Living Room', name: 'TV Unit', icon: Icons.tv_rounded, basePrice: 2500, packingPrice: 600, volumeCft: 30, laborFactor: 2.0),
  InventoryItem(id: 'l7', category: 'Living Room', name: 'Recliner Chair', icon: Icons.event_seat_rounded, basePrice: 1800, packingPrice: 500, volumeCft: 30),

  // Electronics
  InventoryItem(id: 'e1', category: 'Electronics', name: 'LED TV Small', icon: Icons.tv_rounded, basePrice: 1500, packingPrice: 600, volumeCft: 10, isFragile: true),
  InventoryItem(id: 'e2', category: 'Electronics', name: 'LED TV Large', icon: Icons.tv_rounded, basePrice: 3000, packingPrice: 1200, volumeCft: 25, isFragile: true),
  InventoryItem(id: 'e3', category: 'Electronics', name: 'Refrigerator Small', icon: Icons.kitchen_rounded, basePrice: 3500, packingPrice: 800, volumeCft: 40, weightKg: 80),
  InventoryItem(id: 'e4', category: 'Electronics', name: 'Double Door Fridge', icon: Icons.kitchen_rounded, basePrice: 6000, packingPrice: 1500, volumeCft: 90, weightKg: 150, laborFactor: 2.5),
  InventoryItem(id: 'e5', category: 'Electronics', name: 'Washing Machine', icon: Icons.local_laundry_service_rounded, basePrice: 3000, packingPrice: 700, volumeCft: 35, weightKg: 70),
  InventoryItem(id: 'e6', category: 'Electronics', name: 'Microwave Oven', icon: Icons.microwave_rounded, basePrice: 1200, packingPrice: 300, volumeCft: 10, weightKg: 20, isFragile: true),
  InventoryItem(id: 'e7', category: 'Electronics', name: 'Air Conditioner', icon: Icons.ac_unit_rounded, basePrice: 4500, packingPrice: 1000, volumeCft: 30, weightKg: 60, dismantlingRequired: true),

  // Boxes
  InventoryItem(id: 'x1', category: 'Boxes', name: 'Small Box', icon: Icons.inventory_2_rounded, basePrice: 300, packingPrice: 100, volumeCft: 1.5),
  InventoryItem(id: 'x2', category: 'Boxes', name: 'Medium Box', icon: Icons.inventory_2_rounded, basePrice: 500, packingPrice: 150, volumeCft: 3.0),
  InventoryItem(id: 'x3', category: 'Boxes', name: 'Large Box', icon: Icons.inventory_2_rounded, basePrice: 800, packingPrice: 250, volumeCft: 5.0),
  InventoryItem(id: 'x4', category: 'Boxes', name: 'Fragile Box', icon: Icons.inventory_2_rounded, basePrice: 1200, packingPrice: 500, volumeCft: 3.0, isFragile: true),
  InventoryItem(id: 'x5', category: 'Boxes', name: 'Suitcase', icon: Icons.luggage_rounded, basePrice: 400, packingPrice: 50, volumeCft: 5.0),
  InventoryItem(id: 'x6', category: 'Boxes', name: 'Plastic Bin', icon: Icons.delete_outline_rounded, basePrice: 600, packingPrice: 50, volumeCft: 4.0),
];
