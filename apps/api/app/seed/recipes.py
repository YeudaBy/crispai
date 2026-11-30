"""Demo recipes written as plain text, the way users paste them. The seed command runs them
through the real ingredient parser and timer detector."""

from dataclasses import dataclass, field


@dataclass(frozen=True)
class SeedRecipe:
    title: str
    language: str
    description: str
    servings: int
    prep: int
    cook: int
    difficulty: str
    ingredients: str
    steps: tuple[str, ...]
    tags: tuple[str, ...] = ()
    categories: tuple[str, ...] = ()
    cuisine: str | None = None
    dietary: tuple[str, ...] = ()
    temperature_c: dict[int, int] = field(default_factory=dict)  # step index -> °C


RECIPES: tuple[SeedRecipe, ...] = (
    SeedRecipe(
        "שקשוקה", "he", "ביצים עלומות ברוטב עגבניות פיקנטי. ארוחת בוקר ישראלית קלאסית.",
        4, 10, 25, "easy",
        """2 כפות שמן זית
1 בצל, קצוץ דק
3 שיני שום, כתושות
1 פלפל אדום, פרוס
800 גרם עגבניות מרוסקות
1 כפית פפריקה מתוקה
1 כפית כמון
6 ביצים
מלח לפי הטעם
פטרוזיליה (לא חובה)""",
        (
            "מחממים את השמן במחבת רחבה ומטגנים את הבצל 5 דקות עד שמזהיב.",
            "מוסיפים שום, פלפל ותבלינים ומטגנים עוד 2 דקות.",
            "מוסיפים את העגבניות ומבשלים על אש בינונית 10-12 דקות עד שהרוטב מסמיך.",
            "יוצרים גומות ברוטב, שוברים לתוכן את הביצים, מכסים ומבשלים 6 דקות.",
        ),
        ("ביצים", "מחבת אחת"), ("breakfast",), "israeli", ("vegetarian", "gluten_free"),
    ),
    SeedRecipe(
        "חלה מתוקה", "he", "חלה רכה ואוורירית לשבת, בקליעה של שישה.",
        2, 30, 30, "medium",
        """1 ק"ג קמח לבן
1 שקית שמרים יבשים
חצי כוס סוכר
2 כפיות מלח
2 ביצים
חצי כוס שמן
כוס וחצי מים פושרים
1 חלמון להברשה""",
        (
            "מערבבים קמח, שמרים וסוכר בקערת המיקסר.",
            "מוסיפים ביצים, שמן ומים ולשים 8 דקות. מוסיפים מלח ולשים עוד 2 דקות.",
            "מכסים ומתפיחים שעה וחצי עד שהבצק מכפיל את נפחו.",
            "מחלקים לשתי חלות, קולעים, מתפיחים שוב חצי שעה ומברישים בחלמון.",
            "אופים 25-30 דקות עד שהחלות שזופות.",
        ),
        ("שבת", "לחם"), ("baking",), "ashkenazi", ("parve",), {4: 180},
    ),
    SeedRecipe(
        "חומוס ביתי", "he", "חומוס קטיפתי מגרגרים יבשים, כמו בחומוסיה.",
        6, 15, 90, "medium",
        """לחומוס:
2 כוסות גרגרי חומוס יבשים
1 כפית סודה לשתייה
3/4 כוס טחינה גולמית
1 לימון, סחוט
2 שיני שום
1 כפית מלח
חצי כוס מי בישול
להגשה:
3 כפות שמן זית
1 כפית פפריקה
חופן פטרוזיליה, קצוצה""",
        (
            "משרים את החומוס בלילה עם חצי כפית סודה לשתייה.",
            "מסננים, מכסים במים טריים עם יתרת הסודה ומבשלים שעה וחצי עד שהגרגרים רכים מאוד.",
            "טוחנים את החומוס החם עם טחינה, לימון, שום ומלח, ומוסיפים מי בישול עד למרקם חלק.",
            "מורחים בצלחת, יוצקים שמן זית ומפזרים פפריקה ופטרוזיליה.",
        ),
        ("טבעוני", "ממרח"), ("sauce",), "middle_eastern", ("vegan", "gluten_free"),
    ),
    SeedRecipe(
        "מרק עדשים כתומות", "he", "מרק חורפי מהיר וממלא.",
        6, 10, 30, "easy",
        """2 כפות שמן זית
1 בצל גדול, קצוץ
2 גזרים, קצוצים
2 כוסות עדשים כתומות, שטופות
1 כפית כורכום
2 כפיות כמון
2 ליטר מים
1 לימון""",
        (
            "מטגנים את הבצל והגזר בשמן 8 דקות.",
            "מוסיפים עדשים, תבלינים ומים, מביאים לרתיחה ומבשלים 20 דקות.",
            "טוחנים בבלנדר מוט ומתבלים במיץ לימון.",
        ),
        ("מרק", "חורף"), ("soup",), "middle_eastern", ("vegan", "gluten_free"),
    ),
    SeedRecipe(
        "עוגת שוקולד בחושה", "he", "העוגה שכל אחד צריך: מערבבים בקערה אחת ואופים.",
        12, 15, 35, "easy",
        """לעוגה:
2 כוסות קמח
כוס וחצי סוכר
חצי כוס קקאו
1 שקית אבקת אפייה
3 ביצים
כוס שמן
כוס מים רותחים
לציפוי:
200 גרם שוקולד מריר
חצי כוס קרם קוקוס""",
        (
            "# העוגה",
            "מערבבים את החומרים היבשים בקערה גדולה.",
            "מוסיפים ביצים ושמן, ולבסוף מים רותחים, ומערבבים עד לבלילה חלקה.",
            "יוצקים לתבנית ואופים 35 דקות.",
            "# הציפוי",
            "מחממים את קרם הקוקוס, ממיסים בו את השוקולד ויוצקים על העוגה המצוננת.",
        ),
        ("שוקולד", "קערה אחת"), ("dessert",), None, ("parve",), {2: 170},
    ),
    SeedRecipe(
        "סלט ישראלי", "he", "קצוץ דק, עם שמן זית ולימון.",
        4, 15, 0, "easy",
        """4 עגבניות
3 מלפפונים
1 בצל סגול
חופן פטרוזיליה
3 כפות שמן זית
1 לימון, סחוט
מלח לפי הטעם""",
        (
            "קוצצים את כל הירקות לקוביות קטנות מאוד.",
            "מתבלים בשמן, לימון ומלח רגע לפני ההגשה.",
        ),
        ("סלט", "קיץ"), ("salad",), "israeli", ("vegan", "gluten_free"),
    ),
    SeedRecipe(
        "עוף בזיגוג סילאן", "he", "שוקיים עסיסיות ברוטב שום ולימון, עם זיגוג סילאן מבריק.",
        4, 20, 50, "easy",
        """לעוף:
8 שוקי עוף
1 כפית מלח
חצי כפית פלפל שחור
לרוטב:
4 שיני שום, כתושות
2 כפות שמן זית
1 לימון, סחוט
1 כפית פפריקה מעושנת
לזיגוג:
3 כפות סילאן
1 כף רוטב סויה
1 כפית חרדל דיז'ון
1 כף שומשום, קלוי""",
        (
            "# העוף והרוטב",
            "מתבלים את העוף במלח ופלפל.",
            "מערבבים שום, שמן, לימון ופפריקה, מצפים את העוף ומשרים 20 דקות.",
            "אופים את העוף 35 דקות.",
            "# הזיגוג",
            "מערבבים סילאן, סויה וחרדל ומברישים את העוף.",
            "מחזירים לתנור ל-15 דקות נוספות ומפזרים שומשום.",
        ),
        ("עוף", "ארוחת ערב"), ("main",), "israeli", ("dairy_free", "kosher_meat"), {2: 200, 4: 220},
    ),
    SeedRecipe(
        "Classic Margherita Pizza", "en", "Crisp, blistered crust with tomato, mozzarella and basil.",
        2, 20, 10, "medium",
        """For the dough:
500 g bread flour
325 ml warm water
1 tsp instant yeast
2 tsp salt
For the topping:
200 g canned tomatoes, crushed
250 g fresh mozzarella, torn
a handful of basil leaves
2 tbsp olive oil""",
        (
            "Mix flour, water and yeast, then knead in the salt for 10 minutes.",
            "Let the dough rise for 2 hours, then divide into two balls.",
            "Heat the oven with a baking steel for 45 minutes.",
            "Stretch a ball, top with tomatoes and mozzarella, and bake 7–9 minutes.",
            "Finish with basil and a drizzle of olive oil.",
        ),
        ("pizza", "weekend"), ("main", "baking"), "italian", ("vegetarian",), {2: 260},
    ),
    SeedRecipe(
        "Weeknight Chicken Curry", "en", "A fragrant curry on the table in 40 minutes.",
        4, 15, 25, "easy",
        """2 tbsp vegetable oil
1 large onion, diced
3 cloves garlic, minced
1 tbsp grated ginger
2 tbsp curry powder
1 lb chicken thighs, cut into chunks
1 can coconut milk (400 ml)
1 cup chicken stock
salt to taste
fresh cilantro, for serving""",
        (
            "Fry the onion in oil for 8 minutes until soft and golden.",
            "Add garlic, ginger and curry powder and cook 1 minute.",
            "Add the chicken, coconut milk and stock; simmer 20 minutes.",
            "Season and serve with rice and cilantro.",
        ),
        ("curry", "weeknight"), ("main",), "indian", ("gluten_free", "dairy_free"),
    ),
    SeedRecipe(
        "Banana Bread", "en", "Moist, tender and the best use for very ripe bananas.",
        10, 15, 60, "easy",
        """3 ripe bananas, mashed
1/3 cup melted butter
3/4 cup sugar
1 egg, beaten
1 tsp vanilla extract
1 tsp baking soda
a pinch of salt
1 1/2 cups all-purpose flour
1/2 cup walnuts, chopped (optional)""",
        (
            "Mix the mashed bananas with the melted butter.",
            "Stir in sugar, egg and vanilla, then the baking soda and salt.",
            "Fold in the flour (and walnuts) until just combined.",
            "Bake for 55–65 minutes, then cool for 10 minutes before slicing.",
        ),
        ("baking", "bananas"), ("baking", "dessert"), "american", ("vegetarian",), {3: 175},
    ),
    SeedRecipe(
        "Creamy Tomato Soup", "en", "Silky, comforting and made from pantry staples.",
        4, 10, 30, "easy",
        """2 tbsp butter
1 onion, chopped
2 cloves garlic
2 cans whole tomatoes (800 g)
2 cups vegetable stock
1/2 cup heavy cream
1 tsp sugar
salt and pepper to taste""",
        (
            "Melt the butter and cook the onion and garlic for 6 minutes.",
            "Add tomatoes, stock and sugar, and simmer 20 minutes.",
            "Blend until smooth, stir in the cream and season.",
        ),
        ("soup", "comfort food"), ("soup",), "american", ("vegetarian", "gluten_free"),
    ),
    SeedRecipe(
        "Lemon Garlic Roast Chicken", "en", "Juicy roast chicken with crisp skin and pan juices.",
        4, 15, 75, "medium",
        """1 whole chicken (about 1.6 kg)
1 lemon, halved
1 head garlic, halved
2 tbsp olive oil
2 tsp salt
1 tsp black pepper
a few sprigs of thyme""",
        (
            "Pat the chicken dry and season it all over with salt and pepper.",
            "Stuff with lemon, garlic and thyme, and rub with olive oil.",
            "Roast for 1 hour and 15 minutes, until the juices run clear.",
            "Rest for 10 minutes before carving.",
        ),
        ("sunday roast",), ("main",), "french", ("gluten_free", "dairy_free"), {2: 200},
    ),
    SeedRecipe(
        "Overnight Oats", "en", "Five minutes tonight, breakfast ready tomorrow.",
        1, 5, 0, "easy",
        """1/2 cup rolled oats
1/2 cup milk
1/4 cup yogurt
1 tbsp chia seeds
1 tsp honey
berries, for serving""",
        (
            "Stir everything except the berries together in a jar.",
            "Cover and chill for at least 4 hours, or overnight.",
            "Top with berries and serve cold.",
        ),
        ("make ahead",), ("breakfast",), None, ("vegetarian",),
    ),
)  # fmt: skip
