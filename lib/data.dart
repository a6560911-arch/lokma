import 'package:flutter/material.dart';

const kRed = Color(0xFFEF2A39);
const kRedLight = Color(0xFFFB7979);
const kCream = Color(0xFFFAF6F6);
const kInk = Color(0xFF1E1416);
const kAmber = Color(0xFFFFB703);
const kGreen = Color(0xFF2BB673);

/// Dish ids that have a real photo in assets/food/<id>.jpg
const Set<String> kPhotoIds = {
  'alfredo','baba','baklava','bamia','basbousa','basterma_eggs','bechamel','beef_burger','bessara','calamari','cappuccino','cheesecake','chicken_burger','chicken_pane','double_burger','fatta','feteer','feteer_mix','fish_fillet','fried_chicken','fried_family','fried_fish','ful','ful_tahini','grilled_chicken','grilled_fish','hamam','hawawshi','hawawshi_cheese','hotdog','hummus','iced_coffee','karkade','kebab','kebab_chicken','kofta','koshary','koshary_royal','kunafa','kunafa_mango','lamb_chops','lemon_mint','lentil_soup','lisan','liver_grill','mac_cheese','mahalabia','mahshi','mango_juice','margherita','mixed_grill','molokhia','om_ali','omelette','orange_juice','pepperoni','qatayef','shakshouka','shawarma','shish_tawook','shrimp','shrimp_rice','strawberry_juice','sugarcane','tabbouleh','tea','turkish_coffee','waffle','zalabia'
};

class Cat {
  final String id, ar, en, emoji;
  const Cat(this.id, this.ar, this.en, this.emoji);
}

const List<Cat> kCats = [
  Cat('burgers', 'برجر', 'Burgers', '🍔'),
  Cat('chicken', 'فراخ', 'Chicken', '🍗'),
  Cat('grills', 'مشويات', 'Grills', '🍢'),
  Cat('egyptian', 'أكل مصري', 'Egyptian', '🥘'),
  Cat('sandwiches', 'سندوتشات', 'Sandwiches', '🌯'),
  Cat('pizzapasta', 'بيتزا ومكرونة', 'Pizza & Pasta', '🍕'),
  Cat('seafood', 'مأكولات بحرية', 'Seafood', '🦐'),
  Cat('breakfast', 'فطار', 'Breakfast', '🍳'),
  Cat('sides', 'مقبلات وسلطات', 'Sides & Salads', '🥗'),
  Cat('desserts', 'حلويات', 'Desserts', '🍰'),
  Cat('hot', 'مشروبات ساخنة', 'Hot drinks', '☕'),
  Cat('cold', 'عصائر ومشروبات باردة', 'Juices & cold', '🥤'),
];

Cat catOf(String id) => kCats.firstWhere((c) => c.id == id);

class Restaurant {
  final String id, ar, en, tagAr, tagEn, emoji;
  final double rating;
  final int mins, fee;
  final bool dineIn;
  final Color color;
  final String hero; // dish id used as cover photo
  const Restaurant(this.id, this.ar, this.en, this.tagAr, this.tagEn, this.emoji,
      this.rating, this.mins, this.fee, this.dineIn, this.color, this.hero);
}

const List<Restaurant> kRests = [
  Restaurant('r_burger', 'لقمة برجر هاوس', 'Lokma Burger House', 'برجر وبطاطس وصوصات', 'Burgers, fries & sauces', '🍔', 4.7, 25, 15, true, Color(0xFFEF2A39), 'double_burger'),
  Restaurant('r_chicken', 'فراخ الكبير', 'El Kebeer Chicken', 'فراخ مقلية ومشوية', 'Fried & grilled chicken', '🍗', 4.6, 30, 15, false, Color(0xFFFF7A00), 'fried_chicken'),
  Restaurant('r_grill', 'مشويات الواحة', 'El Waha Grills', 'كباب وكفتة وطواجن', 'Kebab, kofta & mixed grill', '🍢', 4.8, 40, 20, true, Color(0xFFB3261E), 'mixed_grill'),
  Restaurant('r_hara', 'كشري وفول الحارة', 'El Hara Koshary & Ful', 'أكل شارع مصري أصلي', 'Authentic Egyptian street food', '🥘', 4.5, 20, 10, false, Color(0xFF8D5A2B), 'koshary'),
  Restaurant('r_beit', 'بيت الأكل المصري', 'Beit El Akl El Masry', 'أكل بيتي: ملوخية ومحشي وفتة', 'Home cooking: molokhia, mahshi, fatta', '🍲', 4.9, 45, 20, true, Color(0xFF2E7D32), 'mahshi'),
  Restaurant('r_bahr', 'بحر وشواطئ', 'Bahr Seafood', 'سمك وجمبري وكالاماري', 'Fish, shrimp & calamari', '🦐', 4.6, 40, 25, true, Color(0xFF0277BD), 'shrimp'),
  Restaurant('r_napoli', 'نابولي بيتزا وباستا', 'Napoli Pizza & Pasta', 'بيتزا بالفرن وباستا', 'Oven pizza & pasta', '🍕', 4.5, 35, 15, true, Color(0xFFD84315), 'margherita'),
  Restaurant('r_reef', 'فطير الريف', 'El Reef Feteer', 'فطير وفطار مصري', 'Feteer & Egyptian breakfast', '🥞', 4.7, 30, 10, true, Color(0xFF6D4C41), 'feteer'),
  Restaurant('r_saraya', 'حلواني السرايا', 'El Saraya Sweets', 'شرقي وغربي', 'Oriental & western sweets', '🍰', 4.8, 25, 10, true, Color(0xFFC2185B), 'kunafa'),
  Restaurant('r_rokn', 'عصير وقهوة الركن', 'El Rokn Juice & Coffee', 'عصائر طازجة وقهوة', 'Fresh juice & coffee', '🥤', 4.6, 15, 8, false, Color(0xFF00897B), 'sugarcane'),
];

Restaurant restOf(String id) => kRests.firstWhere((r) => r.id == id);

class Item {
  final String id, ar, en, dAr, dEn, cat, rest, emoji;
  final int price;
  final bool veg, sizes;
  final double rating;
  final int mins, kcal;
  const Item(this.id, this.ar, this.en, this.dAr, this.dEn, this.price,
      this.cat, this.rest, this.emoji,
      {this.veg = false,
      this.sizes = true,
      this.rating = 4.5,
      this.mins = 25,
      this.kcal = 500});
  bool get hasPhoto => kPhotoIds.contains(id);
}

const List<Item> kItems = [
  // Burgers
  Item('beef_burger', 'برجر لحم كلاسيك', 'Classic Beef Burger', 'قطعة لحم بلدي مشوية مع خس وطماطم وجبنة وصوص لقمة الخاص', 'Grilled beef patty with lettuce, tomato, cheese and Lokma sauce', 95, 'burgers', 'r_burger', '🍔', rating: 4.7, kcal: 620),
  Item('double_burger', 'دبل تشيز برجر', 'Double Cheese Burger', 'قطعتين لحم وجبنة شيدر مضاعفة وصوص مدخن', 'Two beef patties, double cheddar and smoky sauce', 140, 'burgers', 'r_burger', '🍔', rating: 4.8, kcal: 890),
  Item('chicken_burger', 'برجر فراخ كرسبي', 'Crispy Chicken Burger', 'صدور فراخ مقرمشة مع كول سلو وصوص حار', 'Crispy chicken breast with coleslaw and spicy sauce', 85, 'burgers', 'r_burger', '🍔', rating: 4.6, kcal: 580),
  Item('fries', 'بطاطس مقلية', 'French Fries', 'بطاطس ذهبية مقرمشة مع الكاتشب والثوم', 'Golden crispy fries with ketchup and garlic dip', 30, 'sides', 'r_burger', '🍟', veg: true, rating: 4.5, mins: 15, kcal: 380),
  // Chicken
  Item('fried_chicken', 'فراخ مقلية (٤ قطع)', 'Fried Chicken (4 pcs)', 'فراخ مقرمشة بتتبيلة سرية مع بطاطس وكول سلو', 'Crispy chicken in a secret spice mix with fries and coleslaw', 150, 'chicken', 'r_chicken', '🍗', rating: 4.7, kcal: 950),
  Item('grilled_chicken', 'نص فرخة مشوية', 'Half Grilled Chicken', 'نص فرخة مشوية على الفحم مع أرز وسلطة وثومية', 'Charcoal-grilled half chicken with rice, salad and garlic sauce', 130, 'chicken', 'r_chicken', '🍗', rating: 4.6, kcal: 720),
  Item('chicken_pane', 'فراخ بانيه', 'Chicken Pané', 'شرائح فراخ بانيه مع بطاطس وسلطة خضراء', 'Breaded chicken cutlets with fries and green salad', 110, 'chicken', 'r_chicken', '🥗', rating: 4.5, kcal: 760),
  // Grills
  Item('kofta', 'كفتة مشوية (نص كيلو)', 'Grilled Kofta (500 g)', 'كفتة بلدي على الفحم مع طحينة وعيش وسلطة', 'Charcoal kofta with tahini, bread and salad', 210, 'grills', 'r_grill', '🍢', sizes: false, rating: 4.8, mins: 40, kcal: 900),
  Item('kebab', 'كباب حلة', 'Kebab Halla', 'كباب لحم ضاني بالصوص والبصل في الفرن', 'Lamb kebab baked in the oven with onion sauce', 260, 'grills', 'r_grill', '🍖', sizes: false, rating: 4.7, mins: 45, kcal: 850),
  Item('mixed_grill', 'ميكس جريل للفردين', 'Mixed Grill for Two', 'كفتة وكباب وشيش طاووق وريش مع أرز وسلطات', 'Kofta, kebab, shish tawook and lamb chops with rice and salads', 390, 'grills', 'r_grill', '🍢', sizes: false, rating: 4.9, mins: 50, kcal: 1400),
  Item('shish_tawook', 'شيش طاووق', 'Shish Tawook', 'مكعبات فراخ متبلة مشوية مع ثومية وعيش', 'Marinated grilled chicken cubes with garlic sauce and bread', 150, 'grills', 'r_grill', '🍢', rating: 4.7, mins: 35, kcal: 640),
  // Egyptian
  Item('koshary', 'كشري مصري', 'Egyptian Koshary', 'أرز ومكرونة وعدس وحمص مع صلصة وتقلية بصل ودقة', 'Rice, pasta, lentils and chickpeas with tomato sauce, crispy onions and garlic vinegar', 45, 'egyptian', 'r_hara', '🥘', veg: true, rating: 4.8, mins: 15, kcal: 650),
  Item('ful', 'فول مدمس', 'Ful Medames', 'فول مدمس بزيت الزيتون والليمون والكمون', 'Slow-cooked fava beans with olive oil, lemon and cumin', 25, 'egyptian', 'r_hara', '🫘', veg: true, rating: 4.6, mins: 10, kcal: 330),
  Item('taameya', 'طعمية (٦ أقراص)', 'Ta\'ameya (6 pcs)', 'طعمية مصرية بالفول والكزبرة الخضراء مع سلطة وطحينة', 'Egyptian fava falafel with fresh herbs, salad and tahini', 25, 'egyptian', 'r_hara', '🧆', veg: true, sizes: false, rating: 4.7, mins: 10, kcal: 420),
  Item('molokhia', 'ملوخية بالفراخ', 'Molokhia with Chicken', 'ملوخية خضراء بالتقلية والفراخ مع أرز وعيش', 'Green molokhia with garlic, chicken, rice and bread', 95, 'egyptian', 'r_beit', '🍲', rating: 4.9, mins: 35, kcal: 700),
  Item('mahshi', 'محشي مشكل', 'Mixed Mahshi', 'كرنب وورق عنب وكوسة وفلفل محشي بالأرز', 'Cabbage, vine leaves, zucchini and peppers stuffed with herbed rice', 110, 'egyptian', 'r_beit', '🥬', veg: true, rating: 4.8, mins: 40, kcal: 560),
  Item('fatta', 'فتة لحمة بالخل والثوم', 'Meat Fatta', 'عيش محمص وأرز وقطع لحم بالصلصة والثوم والخل', 'Crispy bread, rice and tender meat with garlic-vinegar tomato sauce', 160, 'egyptian', 'r_beit', '🍖', rating: 4.8, mins: 40, kcal: 880),
  Item('rice_me3ammar', 'رز معمر بالسمنة', 'Baked Creamy Rice', 'أرز معمر بلدي في الفرن بالقشطة', 'Traditional clay-pot baked rice with cream', 55, 'egyptian', 'r_beit', '🍚', veg: true, rating: 4.6, mins: 35, kcal: 540),
  Item('bechamel', 'مكرونة بشاميل', 'Macaroni Béchamel', 'مكرونة فرن باللحمة المفرومة والبشاميل', 'Oven-baked pasta with minced meat and béchamel', 75, 'egyptian', 'r_beit', '🍝', rating: 4.8, mins: 35, kcal: 760),
  Item('kebda', 'كبدة إسكندراني', 'Alexandrian Liver', 'كبدة بالفلفل والثوم والكمون على الطريقة الإسكندراني', 'Liver sautéed with chili, garlic and cumin, Alexandria style', 70, 'egyptian', 'r_hara', '🥩', rating: 4.5, mins: 20, kcal: 480),
  // Sandwiches
  Item('shawarma', 'شاورما فراخ', 'Chicken Shawarma', 'شاورما فراخ بالثومية والمخلل في عيش صاج', 'Chicken shawarma with garlic sauce and pickles in saj bread', 65, 'sandwiches', 'r_chicken', '🌯', rating: 4.7, mins: 15, kcal: 560),
  Item('hawawshi', 'حواوشي لحمة', 'Hawawshi', 'عيش بلدي محشي لحمة مفرومة متبلة ومشوي في الفرن', 'Baladi bread stuffed with spiced minced meat, oven baked', 60, 'sandwiches', 'r_hara', '🥙', rating: 4.8, mins: 20, kcal: 640),
  // Pizza & pasta
  Item('margherita', 'بيتزا مارجريتا', 'Pizza Margherita', 'صلصة طماطم وموزاريلا وريحان طازج', 'Tomato sauce, mozzarella and fresh basil', 90, 'pizzapasta', 'r_napoli', '🍕', veg: true, rating: 4.6, mins: 30, kcal: 780),
  Item('pepperoni', 'بيتزا بيبروني', 'Pepperoni Pizza', 'شرائح بيبروني وموزاريلا مضاعفة', 'Pepperoni slices and double mozzarella', 125, 'pizzapasta', 'r_napoli', '🍕', rating: 4.7, mins: 30, kcal: 900),
  Item('alfredo', 'مكرونة ألفريدو', 'Fettuccine Alfredo', 'فيتوتشيني بصوص الكريمة والفراخ والمشروم', 'Fettuccine in cream sauce with chicken and mushrooms', 105, 'pizzapasta', 'r_napoli', '🍝', rating: 4.6, mins: 25, kcal: 820),
  Item('feteer', 'فطيرة مشلتتة', 'Feteer Meshaltet', 'فطير مشلتت بالسمن البلدي مع العسل والقشطة', 'Layered feteer with ghee, honey and cream', 70, 'breakfast', 'r_reef', '🥞', veg: true, rating: 4.9, mins: 30, kcal: 720),
  // Seafood
  Item('sayadeya', 'صيادية سمك', 'Sayadeya Fish', 'سمك مقلي على أرز الصيادية بصلصة البصل المحمر', 'Fried fish over caramelized-onion rice', 170, 'seafood', 'r_bahr', '🐟', rating: 4.7, mins: 40, kcal: 780),
  Item('grilled_fish', 'سمك مشوي (قاروص)', 'Grilled Sea Bass', 'قاروص مشوي بالليمون والأعشاب مع أرز وسلطة', 'Lemon-herb grilled sea bass with rice and salad', 220, 'seafood', 'r_bahr', '🐟', sizes: false, rating: 4.7, mins: 45, kcal: 600),
  Item('shrimp', 'جمبري مشوي', 'Grilled Shrimp', 'جمبري جامبو مشوي بالثوم والزبدة', 'Jumbo shrimp grilled with garlic butter', 260, 'seafood', 'r_bahr', '🦐', rating: 4.8, mins: 40, kcal: 520),
  Item('calamari', 'كالاماري مقلي', 'Fried Calamari', 'حلقات كالاماري مقرمشة مع صوص التارتار', 'Crispy calamari rings with tartar sauce', 150, 'seafood', 'r_bahr', '🦑', rating: 4.5, mins: 25, kcal: 560),
  // Breakfast
  Item('shakshouka', 'شكشوكة', 'Shakshouka', 'بيض مطبوخ في صلصة طماطم وفلفل بالتوابل', 'Eggs poached in spiced tomato and pepper sauce', 60, 'breakfast', 'r_reef', '🍳', veg: true, rating: 4.6, mins: 20, kcal: 380),
  Item('basterma_eggs', 'بيض بالبسطرمة', 'Eggs with Basterma', 'بيض مقلي بالبسطرمة مع عيش بلدي', 'Fried eggs with basterma and baladi bread', 80, 'breakfast', 'r_reef', '🍳', sizes: false, rating: 4.6, mins: 15, kcal: 450),
  // Sides
  Item('baba', 'بابا غنوج', 'Baba Ghanoush', 'باذنجان مشوي مع الطحينة والليمون', 'Smoky grilled eggplant with tahini and lemon', 40, 'sides', 'r_grill', '🍆', veg: true, sizes: false, rating: 4.5, mins: 10, kcal: 210),
  Item('tabbouleh', 'تبولة', 'Tabbouleh', 'بقدونس وطماطم وبرغل بالليمون', 'Parsley, tomato and bulgur with lemon', 40, 'sides', 'r_grill', '🥗', veg: true, sizes: false, rating: 4.5, mins: 10, kcal: 160),
  Item('hummus', 'حمص بالطحينة', 'Hummus', 'حمص كريمي بزيت الزيتون', 'Creamy chickpea dip with olive oil', 35, 'sides', 'r_grill', '🥣', veg: true, sizes: false, rating: 4.6, mins: 10, kcal: 240),
  // Desserts
  Item('om_ali', 'أم علي', 'Om Ali', 'حلوى أم علي بالمكسرات واللبن في الفرن', 'Warm bread pudding with nuts and milk', 55, 'desserts', 'r_saraya', '🍮', veg: true, sizes: false, rating: 4.9, mins: 15, kcal: 520),
  Item('basbousa', 'بسبوسة بالقشطة', 'Basbousa with Cream', 'بسبوسة سميد بالقطر والقشطة', 'Semolina cake soaked in syrup with cream', 40, 'desserts', 'r_saraya', '🍰', veg: true, sizes: false, rating: 4.7, mins: 10, kcal: 430),
  Item('kunafa', 'كنافة بالمكسرات', 'Kunafa with Nuts', 'كنافة ناعمة بالقشطة والفستق', 'Fine kunafa with cream and pistachio', 65, 'desserts', 'r_saraya', '🍯', veg: true, sizes: false, rating: 4.8, mins: 15, kcal: 560),
  Item('roz_laban', 'رز بلبن', 'Rice Pudding', 'رز بلبن بالقشطة والقرفة', 'Creamy rice pudding with cinnamon', 30, 'desserts', 'r_saraya', '🥛', veg: true, sizes: false, rating: 4.6, mins: 10, kcal: 340),
  Item('baklava', 'بقلاوة', 'Baklava', 'بقلاوة مقرمشة بالعسل والمكسرات', 'Crispy baklava with honey and nuts', 70, 'desserts', 'r_saraya', '🥮', veg: true, sizes: false, rating: 4.7, mins: 10, kcal: 480),
  // Hot drinks
  Item('tea', 'شاي بالنعناع', 'Mint Tea', 'شاي مصري كشري بالنعناع', 'Egyptian black tea with fresh mint', 15, 'hot', 'r_rokn', '🍵', veg: true, sizes: false, rating: 4.6, mins: 5, kcal: 20),
  Item('turkish_coffee', 'قهوة تركي', 'Turkish Coffee', 'قهوة تركي مظبوط أو سادة أو زيادة', 'Turkish coffee, your sugar level', 25, 'hot', 'r_rokn', '☕', veg: true, sizes: false, rating: 4.7, mins: 5, kcal: 15),
  Item('sahlab', 'سحلب بالمكسرات', 'Sahlab', 'سحلب ساخن بالقرفة وجوز الهند والمكسرات', 'Hot sahlab with cinnamon, coconut and nuts', 40, 'hot', 'r_rokn', '🥛', veg: true, sizes: false, rating: 4.7, mins: 8, kcal: 300),
  Item('cappuccino', 'كابتشينو', 'Cappuccino', 'إسبريسو مع حليب مبخر ورغوة كريمية', 'Espresso with steamed milk and creamy foam', 45, 'hot', 'r_rokn', '☕', veg: true, rating: 4.5, mins: 8, kcal: 120),
  // Cold drinks
  Item('sugarcane', 'عصير قصب', 'Sugarcane Juice', 'عصير قصب طازج مع الليمون', 'Fresh pressed sugarcane with lemon', 20, 'cold', 'r_rokn', '🥤', veg: true, rating: 4.8, mins: 5, kcal: 180),
  Item('mango_juice', 'عصير مانجو', 'Mango Juice', 'مانجو طازجة بدون إضافات', 'Fresh mango, no additives', 40, 'cold', 'r_rokn', '🥭', veg: true, rating: 4.8, mins: 8, kcal: 220),
  Item('strawberry_juice', 'عصير فراولة', 'Strawberry Juice', 'فراولة طازجة مع الحليب أو بدون', 'Fresh strawberry, with or without milk', 40, 'cold', 'r_rokn', '🍓', veg: true, rating: 4.7, mins: 8, kcal: 200),
  Item('karkade', 'كركديه', 'Karkade (Hibiscus)', 'كركديه مثلج أو ساخن', 'Hibiscus tea, iced or hot', 20, 'cold', 'r_rokn', '🥤', veg: true, rating: 4.6, mins: 5, kcal: 70),
  Item('orange_juice', 'عصير برتقال', 'Orange Juice', 'برتقال طازج معصور على الطلب', 'Freshly squeezed orange juice', 35, 'cold', 'r_rokn', '🍊', veg: true, rating: 4.7, mins: 8, kcal: 160),
  Item('lemon_mint', 'ليمون بالنعناع', 'Lemon & Mint', 'ليمون مثلج بالنعناع الطازج', 'Iced lemonade with fresh mint', 30, 'cold', 'r_rokn', '🍋', veg: true, rating: 4.7, mins: 5, kcal: 110),
  Item('tamarind', 'تمر هندي', 'Tamarind', 'تمر هندي مثلج على الطريقة المصرية', 'Chilled tamarind drink, Egyptian style', 20, 'cold', 'r_rokn', '🥤', veg: true, sizes: false, rating: 4.5, mins: 5, kcal: 120),
  Item('iced_coffee', 'آيس كوفي', 'Iced Coffee', 'قهوة مثلجة بالحليب والكراميل', 'Iced coffee with milk and caramel', 50, 'cold', 'r_rokn', '🧋', veg: true, rating: 4.6, mins: 8, kcal: 190),
  // More items
  Item('mombar', 'ممبار محشي', 'Mombar (Stuffed Sausage)', 'ممبار بلدي محشي أرز وتوابل ومشوي', 'Egyptian stuffed sausage with spiced rice, grilled', 85, 'egyptian', 'r_beit', '🌭', veg: false, sizes: false, rating: 4.3, mins: 25, kcal: 600),
  Item('bamia', 'بامية باللحمة', 'Okra with Meat', 'بامية بالصلصة واللحم الضاني مع أرز', 'Okra stew with lamb in tomato sauce, with rice', 120, 'egyptian', 'r_beit', '🍲', veg: false, sizes: true, rating: 4.8, mins: 25, kcal: 600),
  Item('hamam', 'حمام محشي أرز', 'Stuffed Pigeon', 'حمامة محشية فريك أو أرز ومحمرة', 'Pigeon stuffed with freekeh or rice, roasted', 190, 'egyptian', 'r_beit', '🕊️', veg: false, sizes: false, rating: 4.8, mins: 25, kcal: 600),
  Item('ful_tahini', 'فول بالطحينة', 'Ful with Tahini', 'فول مدمس بالطحينة والليمون', 'Fava beans with tahini and lemon', 30, 'egyptian', 'r_hara', '🫘', veg: true, sizes: true, rating: 4.7, mins: 25, kcal: 600),
  Item('koshary_royal', 'كشري ملكي بالفراخ', 'Royal Koshary with Chicken', 'كشري مع قطع فراخ وصلصة حارة', 'Koshary topped with chicken pieces and hot sauce', 85, 'egyptian', 'r_hara', '🥘', veg: false, sizes: true, rating: 4.4, mins: 25, kcal: 600),
  Item('bessara', 'بصارة بالتقلية', 'Bessara', 'بصارة خضراء بالبصل المحمر والعيش', 'Green fava dip with fried onions and bread', 35, 'egyptian', 'r_hara', '🥣', veg: true, sizes: false, rating: 4.4, mins: 25, kcal: 600),
  Item('kofta_tagen', 'طاجن كفتة بالطماطم', 'Kofta Tagine', 'كفتة في صلصة طماطم بالفرن في طاجن فخار', 'Kofta baked in tomato sauce in a clay tagine', 110, 'egyptian', 'r_beit', '🍲', veg: false, sizes: true, rating: 4.8, mins: 25, kcal: 600),
  Item('taameya_sand', 'ساندوتش طعمية', 'Ta\'ameya Sandwich', 'طعمية ساخنة مع سلطة وطحينة', 'Hot ta\'ameya with salad and tahini', 15, 'sandwiches', 'r_hara', '🥙', veg: true, sizes: false, rating: 4.3, mins: 25, kcal: 600),
  Item('ful_sand', 'ساندوتش فول', 'Ful Sandwich', 'فول بالزيت والليمون في عيش بلدي', 'Ful with oil and lemon in baladi bread', 15, 'sandwiches', 'r_hara', '🥙', veg: true, sizes: false, rating: 4.5, mins: 25, kcal: 600),
  Item('kebda_sand', 'ساندوتش كبدة', 'Liver Sandwich', 'كبدة إسكندراني في عيش فينو', 'Alexandrian liver in a roll', 40, 'sandwiches', 'r_hara', '🥙', veg: false, sizes: false, rating: 4.7, mins: 25, kcal: 600),
  Item('kofta_sand', 'ساندوتش كفتة', 'Kofta Sandwich', 'كفتة مشوية مع طحينة وسلطة', 'Grilled kofta with tahini and salad', 55, 'sandwiches', 'r_grill', '🌯', veg: false, sizes: false, rating: 4.7, mins: 25, kcal: 600),
  Item('sogok', 'ساندوتش سجق', 'Sausage Sandwich', 'سجق إسكندراني بالفلفل والثوم', 'Spicy Alexandrian sausage with peppers and garlic', 50, 'sandwiches', 'r_hara', '🌭', veg: false, sizes: false, rating: 4.8, mins: 25, kcal: 600),
  Item('meat_shawarma', 'شاورما لحمة', 'Beef Shawarma', 'شاورما لحم بالطحينة والمخلل', 'Beef shawarma with tahini and pickles', 80, 'sandwiches', 'r_chicken', '🌯', veg: false, sizes: false, rating: 4.4, mins: 25, kcal: 600),
  Item('hawawshi_cheese', 'حواوشي بالجبنة', 'Cheese Hawawshi', 'حواوشي لحمة مع جبنة رومي ذايبة', 'Hawawshi with melted roumi cheese', 75, 'sandwiches', 'r_hara', '🥙', veg: false, sizes: false, rating: 4.6, mins: 25, kcal: 600),
  Item('hotdog', 'هوت دوج', 'Hot Dog', 'سجق فرانكفورتر مع بطاطس ومخلل', 'Frankfurter with fries and pickles', 45, 'sandwiches', 'r_burger', '🌭', veg: false, sizes: false, rating: 4.3, mins: 25, kcal: 600),
  Item('feteer_meat', 'فطير باللحمة المفرومة', 'Feteer with Minced Meat', 'فطير مشلتت محشي لحمة وبصل وفلفل', 'Layered feteer stuffed with minced meat', 95, 'breakfast', 'r_reef', '🥞', veg: false, sizes: true, rating: 4.8, mins: 25, kcal: 600),
  Item('feteer_cheese', 'فطير بالجبنة', 'Feteer with Cheese', 'فطير بالجبنة الرومي والموزاريلا', 'Feteer with roumi and mozzarella', 80, 'breakfast', 'r_reef', '🥞', veg: true, sizes: true, rating: 4.4, mins: 25, kcal: 600),
  Item('feteer_sugar', 'فطير بالسكر والقشطة', 'Sweet Feteer', 'فطير محمر بالسكر والقشطة والعسل', 'Feteer with sugar, cream and honey', 60, 'breakfast', 'r_reef', '🥞', veg: true, sizes: true, rating: 4.3, mins: 25, kcal: 600),
  Item('feteer_mix', 'فطير مشكل', 'Mixed Feteer', 'لحمة وجبنة وخضار مع سلطة', 'Meat, cheese and veggies, with salad', 110, 'breakfast', 'r_reef', '🥞', veg: false, sizes: true, rating: 4.7, mins: 25, kcal: 600),
  Item('omelette', 'أومليت بالجبنة', 'Cheese Omelette', 'أومليت بالجبنة الرومي والعيش', 'Cheese omelette with bread', 45, 'breakfast', 'r_reef', '🍳', veg: true, sizes: false, rating: 4.5, mins: 25, kcal: 600),
  Item('eggs_cheese', 'بيض بالجبنة القريش والطماطم', 'Eggs with Cheese', 'بيض مخفوق بالجبنة والطماطم', 'Scrambled eggs with cheese and tomato', 40, 'breakfast', 'r_reef', '🍳', veg: true, sizes: false, rating: 4.8, mins: 25, kcal: 600),
  Item('pancake', 'بان كيك بالعسل', 'Pancakes', 'بان كيك طري بالعسل والزبدة', 'Fluffy pancakes with honey and butter', 60, 'breakfast', 'r_reef', '🥞', veg: true, sizes: false, rating: 4.4, mins: 25, kcal: 600),
  Item('waffle', 'وافل بالشوكولاتة', 'Chocolate Waffle', 'وافل مقرمش بصوص الشوكولاتة والفراولة', 'Crispy waffle with chocolate and strawberries', 70, 'breakfast', 'r_saraya', '🧇', veg: true, sizes: false, rating: 4.3, mins: 25, kcal: 600),
  Item('bbq_burger', 'برجر باربكيو', 'BBQ Burger', 'لحم مشوي مع صوص باربكيو وحلقات بصل', 'Beef with BBQ sauce and onion rings', 125, 'burgers', 'r_burger', '🍔', veg: false, sizes: true, rating: 4.7, mins: 25, kcal: 600),
  Item('mushroom_burger', 'برجر مشروم سويس', 'Mushroom Swiss Burger', 'لحم مع مشروم وجبنة سويسري', 'Beef with mushrooms and Swiss cheese', 120, 'burgers', 'r_burger', '🍔', veg: false, sizes: true, rating: 4.6, mins: 25, kcal: 600),
  Item('onion_rings', 'حلقات بصل', 'Onion Rings', 'حلقات بصل مقرمشة مع صوص رانش', 'Crispy onion rings with ranch', 40, 'sides', 'r_burger', '🧅', veg: true, sizes: false, rating: 4.8, mins: 10, kcal: 200),
  Item('coleslaw', 'كول سلو', 'Coleslaw', 'كرنب وجزر بصوص كريمي', 'Cabbage and carrot in creamy dressing', 25, 'sides', 'r_chicken', '🥗', veg: true, sizes: false, rating: 4.5, mins: 10, kcal: 200),
  Item('chicken_wings', 'أجنحة فراخ حارة', 'Spicy Chicken Wings', 'أجنحة مقرمشة بصوص بافلو', 'Crispy wings in buffalo sauce', 95, 'chicken', 'r_chicken', '🍗', veg: false, sizes: true, rating: 4.4, mins: 25, kcal: 600),
  Item('nuggets', 'ناجتس فراخ', 'Chicken Nuggets', 'قطع فراخ مقرمشة مع صوصين', 'Crispy chicken nuggets with two sauces', 85, 'chicken', 'r_chicken', '🍗', veg: false, sizes: true, rating: 4.4, mins: 25, kcal: 600),
  Item('fried_family', 'وجبة فراخ عائلية (٨ قطع)', 'Family Fried Chicken (8 pcs)', '٨ قطع فراخ مع بطاطس كبيرة وكول سلو وعيش', '8 pieces with large fries, coleslaw and bread', 290, 'chicken', 'r_chicken', '🍗', veg: false, sizes: false, rating: 4.3, mins: 25, kcal: 600),
  Item('chicken_rice', 'فراخ بالأرز بالخلطة', 'Chicken with Spiced Rice', 'فراخ محمرة على أرز بالشعرية', 'Roasted chicken on vermicelli rice', 105, 'chicken', 'r_beit', '🍗', veg: false, sizes: true, rating: 4.3, mins: 25, kcal: 600),
  Item('quarter_chicken', 'ربع فرخة مشوية', 'Quarter Grilled Chicken', 'ربع فرخة مشوية مع أرز وسلطة', 'Quarter grilled chicken with rice and salad', 75, 'chicken', 'r_chicken', '🍗', veg: false, sizes: false, rating: 4.6, mins: 25, kcal: 600),
  Item('lamb_chops', 'ريش ضاني مشوية', 'Grilled Lamb Chops', 'ريش ضاني على الفحم مع خضار مشوي', 'Charcoal lamb chops with grilled vegetables', 320, 'grills', 'r_grill', '🥩', veg: false, sizes: false, rating: 4.7, mins: 25, kcal: 600),
  Item('liver_grill', 'كبدة مشوية', 'Grilled Liver', 'كبدة مشوية بالفلفل والبصل', 'Grilled liver with peppers and onions', 90, 'grills', 'r_grill', '🥩', veg: false, sizes: false, rating: 4.8, mins: 25, kcal: 600),
  Item('kebab_chicken', 'كباب فراخ', 'Chicken Kebab', 'كباب فراخ مفروم مشوي مع أرز', 'Minced chicken kebab with rice', 140, 'grills', 'r_grill', '🍢', veg: false, sizes: true, rating: 4.4, mins: 25, kcal: 600),
  Item('fried_fish', 'بلطي مقلي', 'Fried Tilapia', 'سمك بلطي مقرمش مع أرز وسلطة طحينة', 'Crispy tilapia with rice and tahini salad', 120, 'seafood', 'r_bahr', '🐟', veg: false, sizes: true, rating: 4.7, mins: 25, kcal: 600),
  Item('fish_fillet', 'فيليه سمك مقلي', 'Fish Fillet', 'فيليه سمك مقرمش مع بطاطس', 'Crispy fish fillet with fries', 130, 'seafood', 'r_bahr', '🐟', veg: false, sizes: true, rating: 4.8, mins: 25, kcal: 600),
  Item('shrimp_tagen', 'جمبري بالطاجن', 'Shrimp Tagine', 'جمبري بالصلصة والثوم في طاجن', 'Shrimp in garlic tomato sauce, baked', 240, 'seafood', 'r_bahr', '🦐', veg: false, sizes: false, rating: 4.3, mins: 25, kcal: 600),
  Item('shrimp_rice', 'أرز بالجمبري', 'Shrimp Rice', 'أرز أصفر مع جمبري وخضار', 'Yellow rice with shrimp and vegetables', 150, 'seafood', 'r_bahr', '🍤', veg: false, sizes: true, rating: 4.8, mins: 25, kcal: 600),
  Item('fish_soup', 'شوربة سمك', 'Fish Soup', 'شوربة سمك بالخضار والتوابل', 'Fish soup with vegetables and spices', 60, 'seafood', 'r_bahr', '🍲', veg: false, sizes: false, rating: 4.6, mins: 25, kcal: 600),
  Item('pizza_ranch', 'بيتزا دجاج رانش', 'Chicken Ranch Pizza', 'فراخ وصوص رانش وموزاريلا', 'Chicken, ranch and mozzarella', 130, 'pizzapasta', 'r_napoli', '🍕', veg: false, sizes: true, rating: 4.8, mins: 25, kcal: 600),
  Item('pizza_veggie', 'بيتزا خضار', 'Veggie Pizza', 'فلفل وزيتون ومشروم وذرة', 'Peppers, olives, mushrooms and corn', 100, 'pizzapasta', 'r_napoli', '🍕', veg: true, sizes: true, rating: 4.3, mins: 25, kcal: 600),
  Item('pizza_cheese', 'بيتزا ٤ أجبان', 'Four Cheese Pizza', 'موزاريلا وشيدر وبارميزان وجبنة زرقاء', 'Mozzarella, cheddar, parmesan and blue cheese', 140, 'pizzapasta', 'r_napoli', '🍕', veg: true, sizes: true, rating: 4.3, mins: 25, kcal: 600),
  Item('lasagna', 'لازانيا باللحمة', 'Beef Lasagna', 'طبقات باستا ولحم وبشاميل', 'Layers of pasta, beef and béchamel', 120, 'pizzapasta', 'r_napoli', '🍝', veg: false, sizes: false, rating: 4.4, mins: 25, kcal: 600),
  Item('penne', 'بيني أرابياتا', 'Penne Arrabbiata', 'مكرونة بصلصة طماطم حارة', 'Penne in spicy tomato sauce', 85, 'pizzapasta', 'r_napoli', '🍝', veg: true, sizes: true, rating: 4.8, mins: 25, kcal: 600),
  Item('mac_cheese', 'مكرونة بالجبنة', 'Mac & Cheese', 'مكرونة كريمي بالشيدر', 'Creamy cheddar macaroni', 80, 'pizzapasta', 'r_napoli', '🧀', veg: true, sizes: true, rating: 4.7, mins: 25, kcal: 600),
  Item('mahalabia', 'مهلبية', 'Mahalabia', 'مهلبية بالمكسرات وماء الورد', 'Milk pudding with nuts and rose water', 30, 'desserts', 'r_saraya', '🍮', veg: true, sizes: false, rating: 4.6, mins: 25, kcal: 420),
  Item('zalabia', 'لقمة القاضي', 'Luqmat El Qadi', 'كرات مقرمشة بالقطر والسمسم', 'Crispy dough balls in syrup', 35, 'desserts', 'r_saraya', '🍩', veg: true, sizes: false, rating: 4.4, mins: 25, kcal: 420),
  Item('kunafa_mango', 'كنافة مانجو', 'Mango Kunafa', 'كنافة بالقشطة وقطع مانجو', 'Kunafa with cream and fresh mango', 75, 'desserts', 'r_saraya', '🥭', veg: true, sizes: false, rating: 4.3, mins: 25, kcal: 420),
  Item('cheesecake', 'تشيز كيك', 'Cheesecake', 'تشيز كيك بصوص فراولة', 'Cheesecake with strawberry sauce', 65, 'desserts', 'r_saraya', '🍰', veg: true, sizes: false, rating: 4.7, mins: 25, kcal: 420),
  Item('ice_cream', 'آيس كريم (٣ سكوب)', 'Ice Cream (3 scoops)', 'فانيليا وشوكولاتة وفراولة', 'Vanilla, chocolate and strawberry', 40, 'desserts', 'r_saraya', '🍨', veg: true, sizes: false, rating: 4.6, mins: 25, kcal: 420),
  Item('qatayef', 'قطايف بالقشطة', 'Qatayef', 'قطايف محشية قشطة ومكسرات', 'Pancake dumplings stuffed with cream and nuts', 50, 'desserts', 'r_saraya', '🥞', veg: true, sizes: false, rating: 4.4, mins: 25, kcal: 420),
  Item('balah', 'بلح الشام', 'Balah El Sham', 'بلح مقرمش بالقطر', 'Crispy syrup-soaked fritters', 35, 'desserts', 'r_saraya', '🍩', veg: true, sizes: false, rating: 4.8, mins: 25, kcal: 420),
  Item('lentil_soup', 'شوربة عدس', 'Lentil Soup', 'شوربة عدس بالكمون والليمون', 'Lentil soup with cumin and lemon', 30, 'sides', 'r_beit', '🥣', veg: true, sizes: false, rating: 4.8, mins: 10, kcal: 200),
  Item('lisan', 'شوربة لسان عصفور', 'Lisan Asfour Soup', 'شوربة بالشعرية والفراخ', 'Orzo soup with chicken', 35, 'sides', 'r_beit', '🥣', veg: false, sizes: false, rating: 4.8, mins: 10, kcal: 200),
  Item('salad_baladi', 'سلطة بلدي', 'Baladi Salad', 'خيار وطماطم وجرجير بالليمون', 'Cucumber, tomato and arugula with lemon', 20, 'sides', 'r_hara', '🥗', veg: true, sizes: false, rating: 4.3, mins: 10, kcal: 200),
  Item('fattoush', 'فتوش', 'Fattoush', 'سلطة خضار بالعيش المحمص', 'Veggie salad with crispy bread', 40, 'sides', 'r_grill', '🥗', veg: true, sizes: false, rating: 4.5, mins: 10, kcal: 200),
  Item('rice_plain', 'أرز بالشعرية', 'Vermicelli Rice', 'أرز مصري بالشعرية', 'Egyptian rice with vermicelli', 30, 'sides', 'r_beit', '🍚', veg: true, sizes: false, rating: 4.7, mins: 10, kcal: 200),
  Item('pickles', 'مخلل مشكل', 'Mixed Pickles', 'مخلل خيار وجزر وليمون', 'Cucumber, carrot and lemon pickles', 15, 'sides', 'r_hara', '🥒', veg: true, sizes: false, rating: 4.4, mins: 10, kcal: 200),
  Item('nescafe', 'نسكافيه', 'Nescafé', 'نسكافيه بالحليب الساخن', 'Instant coffee with hot milk', 30, 'hot', 'r_rokn', '☕', veg: true, sizes: false, rating: 4.4, mins: 10, kcal: 120),
  Item('latte', 'لاتيه', 'Latte', 'إسبريسو مع حليب مبخر', 'Espresso with steamed milk', 55, 'hot', 'r_rokn', '☕', veg: true, sizes: true, rating: 4.8, mins: 10, kcal: 120),
  Item('espresso', 'إسبريسو', 'Espresso', 'شوت إسبريسو مركز', 'Concentrated espresso shot', 35, 'hot', 'r_rokn', '☕', veg: true, sizes: false, rating: 4.5, mins: 10, kcal: 120),
  Item('hot_choc', 'هوت شوكولاتة', 'Hot Chocolate', 'شوكولاتة ساخنة بالقشطة', 'Hot chocolate with whipped cream', 45, 'hot', 'r_rokn', '🍫', veg: true, sizes: false, rating: 4.5, mins: 10, kcal: 120),
  Item('anise', 'ينسون', 'Anise Tea', 'مشروب ينسون ساخن', 'Hot anise drink', 15, 'hot', 'r_rokn', '🍵', veg: true, sizes: false, rating: 4.8, mins: 10, kcal: 120),
  Item('cinnamon_milk', 'قرفة باللبن', 'Cinnamon Milk', 'لبن ساخن بالقرفة والمكسرات', 'Hot milk with cinnamon and nuts', 25, 'hot', 'r_rokn', '🥛', veg: true, sizes: false, rating: 4.4, mins: 10, kcal: 120),
  Item('guava', 'عصير جوافة', 'Guava Juice', 'جوافة طازجة', 'Fresh guava juice', 35, 'cold', 'r_rokn', '🍹', veg: true, sizes: false, rating: 4.8, mins: 10, kcal: 150),
  Item('lemon_juice', 'عصير ليمون', 'Lemon Juice', 'ليمون طازج مثلج', 'Fresh iced lemon juice', 25, 'cold', 'r_rokn', '🍋', veg: true, sizes: false, rating: 4.8, mins: 10, kcal: 150),
  Item('carrot', 'عصير جزر', 'Carrot Juice', 'جزر طازج بالبرتقال', 'Fresh carrot with orange', 30, 'cold', 'r_rokn', '🥕', veg: true, sizes: false, rating: 4.3, mins: 10, kcal: 150),
  Item('pomegranate', 'عصير رمان', 'Pomegranate Juice', 'رمان طازج معصور', 'Freshly pressed pomegranate', 50, 'cold', 'r_rokn', '🍹', veg: true, sizes: false, rating: 4.8, mins: 10, kcal: 150),
  Item('banana_milk', 'موز بلبن', 'Banana Milk', 'موز طازج بالحليب والعسل', 'Banana blended with milk and honey', 35, 'cold', 'r_rokn', '🍌', veg: true, sizes: false, rating: 4.8, mins: 10, kcal: 150),
  Item('sobia', 'سوبيا', 'Sobia', 'مشروب سوبيا بجوز الهند', 'Coconut sobia drink', 20, 'cold', 'r_rokn', '🥤', veg: true, sizes: false, rating: 4.8, mins: 10, kcal: 150),
  Item('erk_sous', 'عرقسوس', 'Erk Sous', 'عرقسوس مثلج', 'Chilled licorice drink', 20, 'cold', 'r_rokn', '🥤', veg: true, sizes: false, rating: 4.5, mins: 10, kcal: 150),
  Item('fruit_cocktail', 'كوكتيل فواكه', 'Fruit Cocktail', 'مانجو وفراولة وموز وقشطة', 'Mango, strawberry, banana and cream', 45, 'cold', 'r_rokn', '🍹', veg: true, sizes: false, rating: 4.5, mins: 10, kcal: 150),
  Item('mojito', 'موهيتو ليمون ونعناع', 'Mojito (no alcohol)', 'ليمون ونعناع وصودا', 'Lime, mint and soda', 40, 'cold', 'r_rokn', '🍹', veg: true, sizes: true, rating: 4.3, mins: 10, kcal: 150),
  Item('milkshake', 'ميلك شيك شوكولاتة', 'Chocolate Milkshake', 'آيس كريم وشوكولاتة وحليب', 'Ice cream, chocolate and milk', 55, 'cold', 'r_rokn', '🥤', veg: true, sizes: true, rating: 4.6, mins: 10, kcal: 150),
  Item('soda', 'مشروب غازي', 'Soft Drink', 'بيبسي أو كوكاكولا أو سفن أب', 'Cola or lemon-lime soda', 15, 'cold', 'r_burger', '🥤', veg: true, sizes: false, rating: 4.7, mins: 10, kcal: 150),
  Item('water', 'مياه معدنية', 'Mineral Water', 'زجاجة مياه ٦٠٠ مل', '600 ml bottle', 8, 'cold', 'r_burger', '💧', veg: true, sizes: false, rating: 4.8, mins: 10, kcal: 150),
];

Item itemOf(String id) => kItems.firstWhere((i) => i.id == id);

const List<String> kExtrasIds = ['cheese', 'sauce', 'spicy', 'drink'];
const Map<String, List<dynamic>> kExtras = {
  'cheese': ['جبنة زيادة', 'Extra cheese', 10],
  'sauce': ['صوص إضافي', 'Extra sauce', 5],
  'spicy': ['حار', 'Make it spicy', 0],
  'drink': ['مشروب غازي', 'Soft drink', 15],
};

/// Bilingual UI strings.
const Map<String, List<String>> kStr = {
  'app': ['لقمة', 'Lokma'],
  'tagline': ['اطلب أكلك المفضل', 'Order your favorite food'],
  'skip': ['تخطي', 'Skip'],
  'next': ['التالي', 'Next'],
  'start': ['يلا نبدأ', 'Let\'s go'],
  'ob1t': ['كل أكل مصر في مكان واحد', 'All of Egypt\'s food in one app'],
  'ob1d': ['برجر وفراخ ومشويات وكشري وملوخية وحلويات وعصائر', 'Burgers, chicken, grills, koshary, molokhia, desserts and juices'],
  'ob2t': ['اطلب لحد باب بيتك', 'Delivered to your door'],
  'ob2d': ['تابع طلبك لحظة بلحظة لحد ما يوصل', 'Track your order step by step until it arrives'],
  'ob3t': ['احجز طاولتك بدون انتظار', 'Book your table, skip the wait'],
  'ob3d': ['اختار المطعم والوقت وعدد الأشخاص وخلاص', 'Pick the place, time and guests. Done.'],
  'welcome': ['أهلاً بيك', 'Welcome'],
  'login_sub': ['سجل بياناتك عشان نجهز طلباتك', 'Enter your details to get started'],
  'name': ['الاسم', 'Name'],
  'phone': ['رقم الموبايل', 'Phone number'],
  'continue': ['متابعة', 'Continue'],
  'guest': ['الدخول كضيف', 'Continue as guest'],
  'hello': ['أهلاً', 'Hello'],
  'deliver_to': ['التوصيل إلى', 'Deliver to'],
  'search_hint': ['دور على أكلة أو مطعم...', 'Search a dish or restaurant...'],
  'categories': ['الأقسام', 'Categories'],
  'popular': ['الأكثر طلباً', 'Popular now'],
  'restaurants': ['المطاعم', 'Restaurants'],
  'see_all': ['عرض الكل', 'See all'],
  'home': ['الرئيسية', 'Home'],
  'explore': ['استكشف', 'Explore'],
  'book': ['احجز', 'Book'],
  'orders': ['طلباتي', 'Orders'],
  'profile': ['حسابي', 'Profile'],
  'egp': ['ج.م', 'EGP'],
  'add': ['أضف للسلة', 'Add to cart'],
  'added': ['تمت الإضافة للسلة', 'Added to cart'],
  'size': ['الحجم', 'Size'],
  'small': ['صغير', 'Small'],
  'regular': ['وسط', 'Regular'],
  'large': ['كبير', 'Large'],
  'extras': ['إضافات', 'Extras'],
  'note': ['ملاحظات للمطعم', 'Notes for the restaurant'],
  'cart': ['السلة', 'Cart'],
  'cart_empty': ['السلة فاضية', 'Your cart is empty'],
  'cart_empty_d': ['ضيف أكلات حلوة وارجع', 'Add something tasty and come back'],
  'browse': ['تصفح الأكل', 'Browse food'],
  'subtotal': ['إجمالي الأصناف', 'Subtotal'],
  'delivery': ['التوصيل', 'Delivery'],
  'discount': ['الخصم', 'Discount'],
  'total': ['الإجمالي', 'Total'],
  'promo': ['كود الخصم', 'Promo code'],
  'apply': ['تطبيق', 'Apply'],
  'promo_ok': ['تم تطبيق خصم ١٠٪', '10% discount applied'],
  'promo_bad': ['الكود غير صحيح', 'Invalid code'],
  'checkout': ['إتمام الطلب', 'Checkout'],
  'address': ['عنوان التوصيل', 'Delivery address'],
  'payment': ['طريقة الدفع', 'Payment method'],
  'cash': ['كاش عند الاستلام', 'Cash on delivery'],
  'card': ['بطاقة (تجريبي)', 'Card (demo)'],
  'wallet': ['محفظة إلكترونية (تجريبي)', 'E-wallet (demo)'],
  'place_order': ['تأكيد الطلب', 'Place order'],
  'order_done': ['تم استلام طلبك!', 'Order received!'],
  'track': ['تابع الطلب', 'Track order'],
  'step1': ['تم استلام الطلب', 'Order placed'],
  'step2': ['جاري التحضير', 'Preparing'],
  'step3': ['الطلب في الطريق', 'On the way'],
  'step4': ['تم التسليم بالهنا', 'Delivered, enjoy!'],
  'book_table': ['احجز طاولة', 'Book a table'],
  'choose_rest': ['اختار المطعم', 'Choose a restaurant'],
  'date': ['التاريخ', 'Date'],
  'time': ['الوقت', 'Time'],
  'guests': ['عدد الأشخاص', 'Guests'],
  'seating': ['مكان الجلوس', 'Seating'],
  'indoor': ['داخلي', 'Indoor'],
  'outdoor': ['خارجي', 'Outdoor'],
  'family': ['عائلات', 'Family'],
  'confirm_book': ['تأكيد الحجز', 'Confirm booking'],
  'booked': ['تم تأكيد الحجز', 'Booking confirmed'],
  'booking_code': ['كود الحجز', 'Booking code'],
  'my_res': ['حجوزاتي', 'My bookings'],
  'no_res': ['مفيش حجوزات لسه', 'No bookings yet'],
  'no_orders': ['مفيش طلبات لسه', 'No orders yet'],
  'cancel': ['إلغاء', 'Cancel'],
  'cancelled': ['ملغي', 'Cancelled'],
  'confirmed': ['مؤكد', 'Confirmed'],
  'reorder': ['اطلب تاني', 'Reorder'],
  'favorites': ['المفضلة', 'Favorites'],
  'no_fav': ['لسه مفيش أكلات مفضلة', 'No favorites yet'],
  'language': ['اللغة', 'Language'],
  'dark': ['الوضع الداكن', 'Dark mode'],
  'addresses': ['عناويني', 'My addresses'],
  'add_address': ['أضف عنوان', 'Add address'],
  'about': ['عن التطبيق والصور', 'About & photo credits'],
  'reset': ['مسح بيانات التطبيق', 'Clear app data'],
  'veg': ['نباتي', 'Veggie'],
  'all': ['الكل', 'All'],
  'sort': ['ترتيب', 'Sort'],
  'by_rating': ['الأعلى تقييماً', 'Top rated'],
  'by_price': ['الأرخص', 'Lowest price'],
  'by_time': ['الأسرع', 'Fastest'],
  'no_results': ['مفيش نتيجة', 'No results'],
  'menu': ['المنيو', 'Menu'],
  'min': ['د', 'min'],
  'kcal': ['سعر حراري', 'kcal'],
  'edit': ['تعديل', 'Edit'],
  'save': ['حفظ', 'Save'],
  'offer1': ['خصم ١٠٪ على أول طلب', '10% off your first order'],
  'offer1d': ['استخدم كود LOKMA10', 'Use code LOKMA10'],
  'offer2': ['احجز طاولتك وفوّت الزحمة', 'Book a table, skip the queue'],
  'offer2d': ['أكتر من ٧ مطاعم', 'More than 7 restaurants'],
  'offer3': ['عصائر طازجة من ٢٠ ج.م', 'Fresh juice from 20 EGP'],
  'offer3d': ['قصب ومانجو وفراولة', 'Sugarcane, mango, strawberry'],
  'items': ['صنف', 'items'],
  'reviews': ['تقييم', 'rating'],
  'today': ['النهاردة', 'Today'],
  'tomorrow': ['بكرة', 'Tomorrow'],
  'table_for': ['طاولة لـ', 'Table for'],
  'demo_orders': ['تجربة تعليمية: الطلبات والحجوزات هنا محلية على جهازك ومش بتتبعت لأي مطعم حقيقي ولا بتتدفع فلوس.', 'Demo only: orders and bookings stay on your device. Nothing is sent to a real restaurant and no money is charged.'],
  'demo_note': ['نسخة تجريبية: كل البيانات محفوظة على جهازك', 'Demo app: all data is stored on your device'],
  'photo_note': ['صور الأكل من Wikimedia Commons بتراخيص حرة. التفاصيل أدناه.', 'Food photos are from Wikimedia Commons under free licenses. Details below.'],
  'home_addr': ['البيت', 'Home'],
  'work_addr': ['الشغل', 'Work'],
  'addr_hint': ['الشارع، المنطقة، المدينة', 'Street, area, city'],
  'order_no': ['طلب رقم', 'Order #'],
  'delivered': ['تم التسليم', 'Delivered'],
  'in_progress': ['جاري التنفيذ', 'In progress'],
  'view': ['عرض', 'View'],
  'rate': ['التقييم', 'Rating'],
  'open_now': ['مفتوح الآن', 'Open now'],
  'dine_in': ['حجز طاولة متاح', 'Table booking available'],
  'delivery_only': ['توصيل فقط', 'Delivery only'],
  'fee': ['رسوم التوصيل', 'Delivery fee'],
  'try_again': ['حاول تاني', 'Try again'],
  'need_name': ['اكتب الاسم', 'Please enter a name'],
  'need_addr': ['اختار أو اكتب عنوان', 'Choose or enter an address'],
  'pick_rest': ['اختار مطعم الأول', 'Pick a restaurant first'],
  'qr_hint': ['اعرض الكود ده عند الوصول', 'Show this code on arrival'],
};
