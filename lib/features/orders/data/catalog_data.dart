import 'models/catalog_item.dart';

/// Catalogue prédéfini d'articles, avec des prix indicatifs (FCFA) courants
/// pour un pressing à Abidjan. Sert de base à l'étape "Articles" de la
/// nouvelle commande et à l'estimation de prix.
const List<CatalogItem> kCatalogItems = [
  CatalogItem(id: 'c_chemise', name: 'Chemise', category: 'Hauts', unitPrice: 1000, iconName: 'checkroom'),
  CatalogItem(id: 'c_tshirt', name: 'T-shirt / Polo', category: 'Hauts', unitPrice: 800, iconName: 'checkroom'),
  CatalogItem(id: 'c_pantalon', name: 'Pantalon', category: 'Bas', unitPrice: 1200, iconName: 'checkroom'),
  CatalogItem(id: 'c_jean', name: 'Jean', category: 'Bas', unitPrice: 1500, iconName: 'checkroom'),
  CatalogItem(id: 'c_jupe', name: 'Jupe', category: 'Bas', unitPrice: 1200, iconName: 'checkroom'),
  CatalogItem(id: 'c_robe', name: 'Robe simple', category: 'Robes', unitPrice: 2000, iconName: 'checkroom'),
  CatalogItem(
    id: 'c_robe_soiree',
    name: 'Robe de soirée',
    category: 'Robes',
    unitPrice: 3500,
    iconName: 'checkroom',
  ),
  CatalogItem(id: 'c_boubou', name: 'Boubou / Tenue traditionnelle', category: 'Tenues', unitPrice: 3000, iconName: 'checkroom'),
  CatalogItem(id: 'c_costume', name: 'Costume 2 pièces', category: 'Tenues', unitPrice: 4500, iconName: 'checkroom'),
  CatalogItem(id: 'c_veste', name: 'Veste / Blazer', category: 'Tenues', unitPrice: 2500, iconName: 'checkroom'),
  CatalogItem(id: 'c_cravate', name: 'Cravate', category: 'Accessoires', unitPrice: 500, iconName: 'checkroom'),
  CatalogItem(id: 'c_drap', name: 'Drap / Parure de lit', category: 'Linge de maison', unitPrice: 2000, iconName: 'bed'),
  CatalogItem(id: 'c_couette', name: 'Couette / Couverture', category: 'Linge de maison', unitPrice: 4000, iconName: 'bed'),
  CatalogItem(id: 'c_rideau', name: 'Rideau (par panneau)', category: 'Linge de maison', unitPrice: 3000, iconName: 'curtains'),
  CatalogItem(id: 'c_serviette', name: 'Serviette de bain', category: 'Linge de maison', unitPrice: 800, iconName: 'bed'),
  CatalogItem(id: 'c_nappe', name: 'Nappe de table', category: 'Linge de maison', unitPrice: 1500, iconName: 'bed'),
];

const List<String> kCatalogCategories = [
  'Hauts',
  'Bas',
  'Robes',
  'Tenues',
  'Accessoires',
  'Linge de maison',
];
