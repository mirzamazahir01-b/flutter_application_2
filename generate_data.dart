import 'dart:io';

void main() {
  final buffer = StringBuffer();
  buffer.writeln('import \'../models/product.dart\';');
  buffer.writeln();
  buffer.writeln('class DummyData {');
  buffer.writeln('  static final List<Product> products = [');

  int counter = 1;

  void addProduct(String path, String category, String subCategory) {
    final file = File(path);
    if (!file.existsSync()) return;
    final extension = path.split('.').last;
    if (extension != 'png' && extension != 'jpg' && extension != 'jpeg' && extension != 'webp' && extension != 'avif') return;

    final relativePath = path.replaceAll('\\', '/');

    buffer.writeln('    Product(');
    buffer.writeln('      id: \'prod_${counter++}\',');
    buffer.writeln('      category: \'$category\',');
    buffer.writeln('      subCategory: \'$subCategory\',');
    buffer.writeln('      name: \'$category $subCategory Item ${counter-1}\',');
    buffer.writeln('      price: ${(1500 + (counter * 317) % 10500).toDouble()},');
    buffer.writeln('      images: [\'$relativePath\'],');
    buffer.writeln('      description: \'High quality $subCategory for $category.\',');
    if (category == 'Bags') {
      buffer.writeln('      size: [\'Standard\', \'Large\'],');
    } else if (category == 'Women' && subCategory == 'Shoes') {
      buffer.writeln('      size: [\'37\', \'38\', \'39\', \'40\'],');
    } else {
      buffer.writeln('      size: [\'S\', \'M\', \'L\', \'XL\'],');
    }
    buffer.writeln('      colors: [\'Black\', \'White\', \'Grey\'],');
    buffer.writeln('      stock: 50,');
    buffer.writeln('      createdAt: DateTime.now().millisecondsSinceEpoch - ${counter * 1000},');
    if (counter % 3 == 0) {
      buffer.writeln('      isTrending: true,');
    }
    buffer.writeln('    ),');
  }

  // Iterate over directories
  final imagesDir = Directory('lib/assets/images');
  if (imagesDir.existsSync()) {
    for (var catEntity in imagesDir.listSync()) {
      if (catEntity is Directory) {
        String catName = catEntity.path.split(Platform.pathSeparator).last;
        String category = '';
        if (catName == 'woman_category') {
          category = 'Women';
        } else if (catName == 'men_category') {
          category = 'Men';
        } else if (catName == 'bag_category') {
          category = 'Bags';
        } else {
          continue;
        }

        for (var subEntity in catEntity.listSync()) {
          if (subEntity is Directory) {
            String subCategory = subEntity.path.split(Platform.pathSeparator).last;
            // capitalize
            subCategory = subCategory.substring(0, 1).toUpperCase() + subCategory.substring(1);
            if (subCategory == 'Most_view') subCategory = 'Most viewed';
            
            for (var fileEntity in subEntity.listSync()) {
              if (fileEntity is File) {
                addProduct(fileEntity.path, category, subCategory);
              }
            }
          } else if (subEntity is File) {
            // maybe un-categorized sub
            // addProduct(subEntity.path, category, 'General');
          }
        }
      }
    }
  }

  buffer.writeln('  ];');
  buffer.writeln('}');
  
  File('lib/data/dummy_data.dart').writeAsStringSync(buffer.toString());
}
