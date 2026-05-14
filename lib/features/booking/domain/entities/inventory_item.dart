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
  final String imageUrl;
  int quantity;

  InventoryItem({
    required this.id,
    required this.category,
    required this.name,
    required this.basePrice,
    this.packingPrice = 0,
    this.volumeCft = 10,
    this.weightKg = 5,
    this.laborFactor = 1.0,
    this.isFragile = false,
    this.dismantlingRequired = false,
    this.imageUrl = '',
    this.quantity = 0,
  });
}

final List<InventoryItem> masterInventory = [
  // Bedroom
  InventoryItem(id: 'b1', category: 'Bedroom', name: 'Single Bed', basePrice: 2500, packingPrice: 500, volumeCft: 45, laborFactor: 1.5, dismantlingRequired: true),
  InventoryItem(id: 'b2', category: 'Bedroom', name: 'Double Bed', basePrice: 4000, packingPrice: 800, volumeCft: 75, laborFactor: 2.0, dismantlingRequired: true),
  InventoryItem(id: 'b3', category: 'Bedroom', name: 'Mattress', basePrice: 1000, packingPrice: 300, volumeCft: 35),
  InventoryItem(id: 'b4', category: 'Bedroom', name: 'Wardrobe Small', basePrice: 3000, packingPrice: 600, volumeCft: 60, laborFactor: 2.5, dismantlingRequired: true),
  InventoryItem(id: 'b5', category: 'Bedroom', name: 'Wardrobe Large', basePrice: 5000, packingPrice: 1000, volumeCft: 120, laborFactor: 4.0, dismantlingRequired: true),
  InventoryItem(id: 'b6', category: 'Bedroom', name: 'Dressing Table', basePrice: 2500, packingPrice: 500, volumeCft: 40, laborFactor: 1.8),
  InventoryItem(id: 'b7', category: 'Bedroom', name: 'Side Table', basePrice: 700, packingPrice: 150, volumeCft: 10),

  // Living Room
  InventoryItem(id: 'l1', category: 'Living Room', name: '1-Seater Sofa', basePrice: 1200, packingPrice: 400, volumeCft: 25),
  InventoryItem(id: 'l2', category: 'Living Room', name: '2-Seater Sofa', basePrice: 2200, packingPrice: 700, volumeCft: 50),
  InventoryItem(id: 'l3', category: 'Living Room', name: '3-Seater Sofa', basePrice: 3500, packingPrice: 1000, volumeCft: 75),
  InventoryItem(id: 'l4', category: 'Living Room', name: 'L-Shape Sofa', basePrice: 7000, packingPrice: 2000, volumeCft: 150, laborFactor: 3.5, dismantlingRequired: true),
  InventoryItem(id: 'l5', category: 'Living Room', name: 'Center Table', basePrice: 1200, packingPrice: 300, volumeCft: 15),
  InventoryItem(id: 'l6', category: 'Living Room', name: 'TV Unit', basePrice: 2500, packingPrice: 600, volumeCft: 30, laborFactor: 2.0),
  InventoryItem(id: 'l7', category: 'Living Room', name: 'Recliner Chair', basePrice: 1800, packingPrice: 500, volumeCft: 30),

  // Electronics
  InventoryItem(id: 'e1', category: 'Electronics', name: 'LED TV Small', basePrice: 1500, packingPrice: 600, volumeCft: 10, isFragile: true),
  InventoryItem(id: 'e2', category: 'Electronics', name: 'LED TV Large', basePrice: 3000, packingPrice: 1200, volumeCft: 25, isFragile: true),
  InventoryItem(id: 'e3', category: 'Electronics', name: 'Refrigerator Small', basePrice: 3500, packingPrice: 800, volumeCft: 40, weightKg: 80),
  InventoryItem(id: 'e4', category: 'Electronics', name: 'Double Door Fridge', basePrice: 6000, packingPrice: 1500, volumeCft: 90, weightKg: 150, laborFactor: 2.5),
  InventoryItem(id: 'e5', category: 'Electronics', name: 'Washing Machine', basePrice: 3000, packingPrice: 700, volumeCft: 35, weightKg: 70),
  InventoryItem(id: 'e6', category: 'Electronics', name: 'Microwave Oven', basePrice: 1200, packingPrice: 300, volumeCft: 10, weightKg: 20, isFragile: true),
  InventoryItem(id: 'e7', category: 'Electronics', name: 'Air Conditioner', basePrice: 4500, packingPrice: 1000, volumeCft: 30, weightKg: 60, dismantlingRequired: true),

  // Boxes
  InventoryItem(id: 'x1', category: 'Boxes', name: 'Small Box', basePrice: 300, packingPrice: 100, volumeCft: 1.5),
  InventoryItem(id: 'x2', category: 'Boxes', name: 'Medium Box', basePrice: 500, packingPrice: 150, volumeCft: 3.0),
  InventoryItem(id: 'x3', category: 'Boxes', name: 'Large Box', basePrice: 800, packingPrice: 250, volumeCft: 5.0),
  InventoryItem(id: 'x4', category: 'Boxes', name: 'Fragile Box', basePrice: 1200, packingPrice: 500, volumeCft: 3.0, isFragile: true),
  InventoryItem(id: 'x5', category: 'Boxes', name: 'Suitcase', basePrice: 400, packingPrice: 50, volumeCft: 5.0),
  InventoryItem(id: 'x6', category: 'Boxes', name: 'Plastic Bin', basePrice: 600, packingPrice: 50, volumeCft: 4.0),
];
