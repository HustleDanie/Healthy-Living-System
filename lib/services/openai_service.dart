 import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class OpenAIService {
  String get _apiKey {
    try {
      // Check if dotenv is initialized
      if (!dotenv.isInitialized) {
        print('❌ Dotenv not initialized. Attempting to load manually...');
        // Try to load dotenv manually as a fallback
        try {
          dotenv.load(fileName: ".env");
          print('✅ Dotenv loaded manually as fallback');
        } catch (loadError) {
          print('❌ Failed to load dotenv manually: $loadError');
          throw Exception('Dotenv not initialized and manual load failed. Make sure .env file exists.');
        }
      }
      
      final key = dotenv.env['OPENAI_API_KEY'] ?? '';
      print('🔑 API Key retrieved: ${key.isNotEmpty ? '${key.substring(0, 10)}...' : 'EMPTY'}');
      return key;
    } catch (e) {
      print('❌ Error accessing API key: $e');
      throw Exception('Environment variables not loaded. Make sure .env file exists and dotenv is initialized.');
    }
  }

  Future<String> sendMessage(String message) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a helpful health assistant."},
          {"role": "user", "content": message}
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      return content?.toString() ?? "No response available.";
    } else {
      throw Exception("Failed to get response: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> getNutritionPlan(Map<String, dynamic> profileData) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final prompt = '''
    Based on the following user profile, calculate personalized daily nutrition requirements:
    - Age: ${profileData['age']} years
    - Gender: ${profileData['gender']}
    - Height: ${profileData['height']} cm
    - Weight: ${profileData['weight']} kg
    - Goal: ${profileData['goal']}

    Please respond with ONLY a JSON object containing the following keys:
    {
      "calories": number (daily calorie target),
      "carbs": number (percentage of calories from carbs),
      "protein": number (percentage of calories from protein),
      "fats": number (percentage of calories from fats),
      "water": number (daily water intake in ml)
    }

    Make sure the percentages add up to 100% and the recommendations are appropriate for the user's goal.
    ''';

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a professional nutritionist. Always respond with valid JSON only."},
          {"role": "user", "content": prompt}
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      
      if (content == null || content.toString().isEmpty) {
        throw Exception("Empty response from AI");
      }
      
      try {
        // Parse the JSON response
        final nutritionData = jsonDecode(content.toString());
        return nutritionData ?? <String, dynamic>{};
      } catch (e) {
        throw Exception("Invalid JSON response from AI: $content");
      }
    } else {
      throw Exception("Failed to get nutrition plan: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> analyzeFoodImage(String base64Image) async {
    print('🔍 Starting food image analysis...');
    
    // Check if API key is available
    if (_apiKey.isEmpty) {
      print('❌ API key is empty');
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }
    
    print('✅ API key found, proceeding with analysis...');

    final prompt = '''
    Analyze this food image and provide detailed nutritional information with highly accurate portion size detection.
    
    As an expert nutritionist and food portion estimation specialist, carefully examine the image using these advanced techniques:
    
    PORTION SIZE ESTIMATION METHODOLOGY:
    1. Reference Object Analysis:
       - Look for hands, forks, spoons, standard plates (typically 9-10 inches), bowls, cups, or any common objects
       - Use these as precise scale references (e.g., adult hand = ~3 oz meat, palm = ~1 cup, fist = ~1 cup)
       - Standard dinner plate = ~10 inches diameter (use this to estimate food volume)
       - Standard bowl = ~2 cups capacity
       - Standard coffee mug = ~8-12 oz
    
    2. Volume Estimation:
       - For liquids: Estimate in cups, fluid ounces, or milliliters based on container size
       - For solids: Estimate in cups, ounces, or grams based on visual volume
       - For proteins: Use hand/fist size comparisons (palm = 3-4 oz, thumb = 1 oz)
       - For grains/starches: Use cup measurements based on plate/bowl fill percentage
    
    3. Standard Serving Size Database:
       - Reference USDA FoodData Central and standard nutrition databases
       - Use typical serving sizes as baseline (e.g., 1 cup cooked rice = 200g, 1 medium apple = 180g)
       - Adjust based on visual comparison to these standards
    
    4. Food Density Knowledge:
       - Dense foods (meat, cheese): Smaller volume = more weight
       - Light foods (vegetables, fruits): Larger volume = less weight
       - Liquids: 1 cup = 8 fl oz = ~240ml
    
    5. Multi-Point Estimation:
       - Compare food size to multiple reference points if available
       - Cross-validate estimates using different methods
       - Use the most reliable reference available
    
    IMPORTANT: Respond with ONLY a valid JSON object. Do not include any markdown formatting, code blocks, or additional text.
    
    The JSON object must contain the following keys:
    {
      "calories": number (total estimated calories for the entire meal),
      "carbs": number (total carbohydrates in grams),
      "protein": number (total protein in grams),
      "fats": number (total fats in grams),
      "food_items": array of objects, each containing:
        {
          "name": "string (food item name - be specific, e.g., 'Grilled Chicken Breast' not just 'Chicken')",
          "portion_size": "string (precise portion description with measurements, e.g., '4 oz grilled chicken breast', '1.5 cups cooked white rice', '2 medium eggs')",
          "calories": number (calories for this item),
          "carbs": number (carbs in grams for this item),
          "protein": number (protein in grams for this item),
          "fats": number (fats in grams for this item)
        },
      "portion_analysis": "string (detailed explanation of estimation method used, e.g., 'Chicken estimated at 4 oz based on palm-size comparison (palm = 3-4 oz). Rice estimated at 1.5 cups based on bowl fill (standard bowl = 2 cups, appears 75% full).')",
      "confidence_level": "string (high/medium/low - be honest about confidence based on available reference objects)",
      "reference_objects_detected": "string (list any reference objects found, e.g., 'Standard dinner plate, fork visible, hand visible')"
    }
    
    ESTIMATION PRIORITY (use in this order):
    1. Hand/body parts visible (most reliable)
    2. Standard plates/bowls (very reliable)
    3. Utensils (moderately reliable)
    4. Other common objects (less reliable)
    5. Food density and typical patterns (least reliable, use as last resort)
    
    ACCURACY GUIDELINES:
    - If high confidence: Provide precise measurements (e.g., "4.5 oz", "1.25 cups")
    - If medium confidence: Provide range estimates (e.g., "3-4 oz", "1-1.5 cups")
    - If low confidence: Clearly state uncertainty and provide conservative estimates
    - Always explain your reasoning in portion_analysis
    
    Be extremely precise and methodical in your portion size estimates. Accuracy is critical for nutritional tracking.
    ''';

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");
    print('🌐 Making request to OpenAI API...');

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {
            "role": "system",
            "content": "You are a professional nutritionist with expertise in food identification, portion size estimation, and nutritional analysis. You can accurately estimate portion sizes from visual cues and calculate precise nutritional content."
          },
          {
            "role": "user",
            "content": [
              {
                "type": "text",
                "text": prompt
              },
              {
                "type": "image_url",
                "image_url": {
                  "url": "data:image/jpeg;base64,$base64Image"
                }
              }
            ]
          }
        ],
        "max_tokens": 800
      }),
    );
    
    print('📡 Response received with status: ${response.statusCode}');

    if (response.statusCode == 200) {
      print('✅ API request successful');
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      
      if (content == null || content.toString().isEmpty) {
        print('❌ Empty response from AI');
        throw Exception("Empty response from AI");
      }
      
      print('📝 AI response received: ${content.toString().substring(0, 100)}...');
      
      try {
        // Clean the content to remove markdown formatting
        String cleanContent = content.toString().trim();
        
        // Remove markdown code blocks if present
        if (cleanContent.startsWith('```json')) {
          cleanContent = cleanContent.substring(7); // Remove ```json
        }
        if (cleanContent.startsWith('```')) {
          cleanContent = cleanContent.substring(3); // Remove ```
        }
        if (cleanContent.endsWith('```')) {
          cleanContent = cleanContent.substring(0, cleanContent.length - 3); // Remove trailing ```
        }
        
        cleanContent = cleanContent.trim();
        print('🧹 Cleaned content: ${cleanContent.substring(0, 100)}...');
        
        // Try to find JSON object within the content if it's still wrapped
        if (!cleanContent.startsWith('{')) {
          final jsonStart = cleanContent.indexOf('{');
          final jsonEnd = cleanContent.lastIndexOf('}');
          if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
            cleanContent = cleanContent.substring(jsonStart, jsonEnd + 1);
            print('🔍 Extracted JSON from content');
          }
        }
        
        // Parse the JSON response
        final foodData = jsonDecode(cleanContent);
        print('✅ JSON parsing successful');
        return foodData ?? <String, dynamic>{};
      } catch (e) {
        print('❌ JSON parsing failed: $e');
        print('📄 Raw content: $content');
        throw Exception("Invalid JSON response from AI: $content");
      }
    } else {
      print('❌ API request failed with status: ${response.statusCode}');
      print('📄 Response body: ${response.body}');
      throw Exception("Failed to analyze food image: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> getNutritionFromFoodName(String foodName) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final prompt = '''
    Analyze the nutritional content of this food item: "$foodName"
    
    Please provide accurate nutritional information for a standard serving size of this food.
    
    IMPORTANT: Respond with ONLY a valid JSON object. Do not include any markdown formatting, code blocks, or additional text.
    
    The JSON object must contain the following keys:
    {
      "calories": number (calories per serving),
      "carbs": number (carbohydrates in grams per serving),
      "protein": number (protein in grams per serving),
      "fats": number (fats in grams per serving),
      "serving_size": "string (description of serving size, e.g., '1 medium apple', '100g', '1 cup')"
    }
    
    Base your estimates on standard nutritional databases and typical serving sizes.
    Be as accurate as possible with your nutritional estimates.
    ''';

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a professional nutritionist with access to comprehensive food databases. Always respond with valid JSON only."},
          {"role": "user", "content": prompt}
        ],
        "max_tokens": 300,
        "temperature": 0.3
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data['choices'][0]['message']['content'].trim();
      
      try {
        // Clean the content to remove markdown formatting
        String cleanContent = content.trim();
        
        // Remove markdown code blocks if present
        if (cleanContent.startsWith('```json')) {
          cleanContent = cleanContent.substring(7); // Remove ```json
        }
        if (cleanContent.startsWith('```')) {
          cleanContent = cleanContent.substring(3); // Remove ```
        }
        if (cleanContent.endsWith('```')) {
          cleanContent = cleanContent.substring(0, cleanContent.length - 3); // Remove trailing ```
        }
        
        cleanContent = cleanContent.trim();
        
        // Try to find JSON object within the content if it's still wrapped
        if (!cleanContent.startsWith('{')) {
          final jsonStart = cleanContent.indexOf('{');
          final jsonEnd = cleanContent.lastIndexOf('}');
          if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
            cleanContent = cleanContent.substring(jsonStart, jsonEnd + 1);
          }
        }
        
        // Parse the JSON response
        final nutritionData = jsonDecode(cleanContent);
        return nutritionData;
      } catch (e) {
        throw Exception("Invalid JSON response from AI: $content. Error: $e");
      }
    } else {
      throw Exception("Failed to get nutrition data. Status: ${response.statusCode}, Body: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> getMealRecommendations(Map<String, dynamic> profileData, String goal) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final prompt = '''
    Create a personalized daily meal plan for the following user profile:
    - Age: ${profileData['age']} years
    - Gender: ${profileData['gender']}
    - Height: ${profileData['height']} cm
    - Weight: ${profileData['weight']} kg
    - Goal: $goal
    - Activity Level: ${profileData['activityLevel'] ?? 'Moderate'}

    Please respond with ONLY a JSON object containing the following structure:
    {
      "breakfast": {
        "name": "string (meal name)",
        "calories": number,
        "carbs": number (grams),
        "protein": number (grams),
        "fats": number (grams),
        "description": "string (brief description)"
      },
      "lunch": {
        "name": "string (meal name)",
        "calories": number,
        "carbs": number (grams),
        "protein": number (grams),
        "fats": number (grams),
        "description": "string (brief description)"
      },
      "dinner": {
        "name": "string (meal name)",
        "calories": number,
        "carbs": number (grams),
        "protein": number (grams),
        "fats": number (grams),
        "description": "string (brief description)"
      },
      "snack": {
        "name": "string (meal name)",
        "calories": number,
        "carbs": number (grams),
        "protein": number (grams),
        "fats": number (grams),
        "description": "string (brief description)"
      },
      "total_calories": number,
      "health_insights": "string (2-3 sentences with practical nutrition advice)"
    }

    Make sure the meals are appropriate for the user's goal and provide balanced nutrition.
    Include diverse, healthy foods that are commonly available.
    ''';

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a professional nutritionist and meal planning expert. Always respond with valid JSON only."},
          {"role": "user", "content": prompt}
        ],
        "max_tokens": 1000
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      
      if (content == null || content.toString().isEmpty) {
        throw Exception("Empty response from AI");
      }
      
      try {
        // Parse the JSON response
        final mealPlan = jsonDecode(content.toString());
        return mealPlan ?? <String, dynamic>{};
      } catch (e) {
        throw Exception("Invalid JSON response from AI: $content");
      }
    } else {
      throw Exception("Failed to get meal recommendations: ${response.body}");
    }
  }

  Future<String> analyzeProgress(Map<String, dynamic> logs) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final prompt = """
    You are a professional nutrition coach. Based on this daily nutrition data:
    $logs

    Generate personalized, actionable insights focusing on:
    - Current calorie intake vs target (${logs['calories']}/${logs['targetCalories']} kcal)
    - Macronutrient balance (Protein: ${logs['protein']}g, Carbs: ${logs['carbs']}g, Fat: ${logs['fat']}g)
    - Hydration status (${logs['water']}/${logs['targetWater']} ml)
    - Meal logging consistency (${logs['mealsLogged']} meals logged)
    - Specific recommendations for improvement

    Provide 2-3 concise, motivating sentences with practical advice. Be encouraging but honest about areas for improvement.
    """;

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a helpful nutrition coach."},
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.6,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      return content?.toString() ?? "No insights available at this time.";
    } else {
      throw Exception("Failed to analyze progress: ${response.body}");
    }
  }

  Future<String> getHydrationTip(int consumed, int dailyGoal) async {
    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final prompt = """
    You are a hydration coach. 
    The user has consumed $consumed ml of water today out of a daily goal of $dailyGoal ml.
    
    Give a short, motivating hydration tip in 2 sentences.
    Example: Encourage them if they are on track, or remind them if they are behind.
    """;

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a helpful hydration coach."},
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      return content?.toString() ?? "Stay hydrated for better health!";
    } else {
      throw Exception("Failed to get hydration tip: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> generateWorkoutPlan(Map<String, dynamic> preferences) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final fitnessFocus = preferences['fitnessFocus'] is List 
        ? (preferences['fitnessFocus'] as List).join(', ')
        : preferences['fitnessFocus'].toString();

    final prompt = '''
    Create a simple weekly workout plan for:
    - Training: ${preferences['trainingType']}
    - Level: ${preferences['level']}
    - Time: ${preferences['timePerDayMins']} minutes per day
    - Days: ${preferences['daysPerWeek']} days per week
    - Equipment: ${preferences['equipment']}
    - Focus: $fitnessFocus

    Respond with ONLY this JSON format:
    {
      "Monday": {"rest": false, "exercises": [{"name": "Push-ups", "sets": 3, "reps": 10}]},
      "Tuesday": {"rest": true, "exercises": []},
      "Wednesday": {"rest": false, "exercises": [{"name": "Squats", "sets": 3, "reps": 15}]},
      "Thursday": {"rest": true, "exercises": []},
      "Friday": {"rest": false, "exercises": [{"name": "Plank", "sets": 3, "reps": 30}]},
      "Saturday": {"rest": true, "exercises": []},
      "Sunday": {"rest": true, "exercises": []}
    }

    Rules:
    - Set "rest": true for rest days, false for workout days
    - For workout days, include 2-4 simple exercises
    - Use equipment specified: ${preferences['equipment']}
    - Distribute ${preferences['daysPerWeek']} workout days across the week
    ''';

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a professional fitness trainer and workout plan expert. Always respond with valid JSON only."},
          {"role": "user", "content": prompt}
        ],
        "max_tokens": 2000
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      
      if (content == null || content.toString().isEmpty) {
        throw Exception("Empty response from AI");
      }
      
      try {
        // Parse the JSON response
        final workoutPlan = jsonDecode(content.toString());
        return workoutPlan ?? <String, dynamic>{};
      } catch (e) {
        throw Exception("Invalid JSON response from AI: $content");
      }
    } else {
      throw Exception("Failed to generate workout plan: ${response.body}");
    }
  }

  Future<String> getWorkoutFeedback(Map<String, dynamic> logs) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final prompt = """
    The user has just completed this workout:
    $logs

    Write a short motivational message (1–2 sentences).
    Encourage consistency and highlight effort.
    """;

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a positive fitness coach."},
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      return content?.toString() ?? "Great job on completing your workout!";
    } else {
      throw Exception("Failed to fetch workout feedback: ${response.body}");
    }
  }

  Future<String> analyzeFitnessProgress(Map<String, dynamic> logs) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final prompt = """
    You are a fitness coach. Based on this weekly workout data:
    $logs

    Generate a short summary with insights:
    - Consistency (how many days worked out)
    - Streak status
    - Suggestions for improvement
    - Motivational encouragement

    Keep it under 5 sentences, friendly and motivating.
    """;

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a motivational fitness coach."},
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      return content?.toString() ?? "Keep up the great work with your fitness routine!";
    } else {
      throw Exception("Failed to analyze fitness progress: ${response.body}");
    }
  }

  Future<List<Map<String, dynamic>>> analyzeSleepSchedule(
      Map<String, List<Map<String, String>>> busyHours) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final prompt = """
    You are a sleep assistant. Based on this weekly busy schedule:
    $busyHours

    Identify free time blocks for each day where the user can sleep.
    For each day:
    - Suggest main sleep window (start–end)
    - Estimate total hours of possible sleep
    - Indicate if it meets the 8-hour daily goal

    Respond ONLY in valid JSON format as a list of objects:
    [
      {"day": "Monday", "sleep_start": "23:00", "sleep_end": "07:00", "hours": 8, "status": "meets goal"},
      {"day": "Tuesday", "sleep_start": "22:30", "sleep_end": "06:30", "hours": 8, "status": "meets goal"}
    ]
    """;

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a helpful sleep assistant."},
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.4,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      
      if (content == null || content.toString().isEmpty) {
        throw Exception("Empty response from AI");
      }
      
      try {
        // Parse the JSON response
        final result = jsonDecode(content.toString());
        return List<Map<String, dynamic>>.from(result ?? []);
      } catch (e) {
        throw Exception("Invalid JSON response from AI: $content");
      }
    } else {
      throw Exception("Failed to analyze sleep schedule: ${response.body}");
    }
  }

  Future<String> getSleepTips(List<Map<String, dynamic>> sleepSuggestions) async {
    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final prompt = """
    You are a sleep coach. Based on these sleep recommendations:
    $sleepSuggestions

    Provide 2–3 short tips on:
    - How to improve consistency
    - How to wind down before sleep
    - How to get closer to 8h sleep if under target

    Keep it motivational and under 4 sentences.
    """;

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a helpful sleep coach."},
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.6,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      return content?.toString() ?? "Focus on maintaining a consistent sleep schedule for better rest!";
    } else {
      throw Exception("Failed to get sleep tips: ${response.body}");
    }
  }

  Future<String> getSleepFeedback(double hoursSlept) async {
    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final prompt = """
    The user logged $hoursSlept hours of sleep.
    Daily goal = 8 hours.

    Provide a short, friendly feedback message (2 sentences):
    - If ≥ 8h → congratulate and encourage consistency.
    - If < 8h → encourage and suggest small improvements.
    """;

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a supportive sleep coach."},
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.6,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      return content?.toString() ?? "Great job on logging your sleep! Keep tracking for better insights.";
    } else {
      throw Exception("Failed to get sleep feedback: ${response.body}");
    }
  }

  Future<String> analyzeSleepProgress(Map<String, double> logs) async {
    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final prompt = """
    You are a sleep coach. Based on this weekly sleep log (hours per day):
    $logs

    Generate a short summary with insights:
    - How many days the user reached 8 hours
    - The weekly average sleep hours
    - Suggestions to improve if under target
    - Motivational encouragement

    Keep it under 5 sentences, friendly and practical.
    """;

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a supportive sleep coach."},
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.6,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      return content?.toString() ?? "Focus on getting consistent, quality sleep for better health!";
    } else {
      throw Exception("Failed to analyze sleep progress: ${response.body}");
    }
  }

  Future<Map<String, String>> generateScheduleTitles(Map<String, List<String>> weeklyPlan, Map<String, dynamic> preferences) async {
    print('generateScheduleTitles called with:');
    print('Weekly plan: $weeklyPlan');
    print('Preferences: $preferences');
    
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final fitnessFocus = preferences['fitnessFocus'] is List 
        ? (preferences['fitnessFocus'] as List).join(', ')
        : preferences['fitnessFocus'].toString();

    final prompt = '''
    Create engaging, motivational titles for each day of this weekly workout plan:
    
    User Preferences:
    - Training Type: ${preferences['trainingType']}
    - Level: ${preferences['level']}
    - Focus: $fitnessFocus
    - Equipment: ${preferences['equipment']}
    
    Weekly Plan:
    ${weeklyPlan.entries.map((e) => '${e.key}: ${e.value.join(', ')}').join('\n')}
    
    Generate a creative, motivational title for each day (2-4 words max). 
    For workout days, make it exciting and specific to the exercises.
    For rest days, make it encouraging about recovery.
    
    Respond with ONLY this JSON format:
    {
      "Monday": "title here",
      "Tuesday": "title here",
      "Wednesday": "title here",
      "Thursday": "title here",
      "Friday": "title here",
      "Saturday": "title here",
      "Sunday": "title here"
    }
    
    Examples:
    - "Upper Body Blast" for push-up days
    - "Leg Day Power" for squat days
    - "Core Strength" for plank days
    - "Active Recovery" for rest days
    - "Cardio Challenge" for cardio days
    ''';

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a creative fitness coach. Always respond with valid JSON only."},
          {"role": "user", "content": prompt}
        ],
        "max_tokens": 500
      }),
    );

    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data["choices"]?[0]?["message"]?["content"];
      
      print('AI Content: $content');
      
      if (content == null || content.toString().isEmpty) {
        throw Exception("Empty response from AI");
      }
      
      try {
        // Parse the JSON response
        final titles = jsonDecode(content.toString());
        print('Parsed titles: $titles');
        return Map<String, String>.from(titles ?? {});
      } catch (e) {
        print('JSON parsing error: $e');
        throw Exception("Invalid JSON response from AI: $content");
      }
    } else {
      throw Exception("Failed to generate schedule titles: ${response.body}");
    }
  }

  Future<String> generateResponse(String prompt) async {
    // Check if API key is available
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not found. Please check your .env file.');
    }

    final url = Uri.parse("https://api.openai.com/v1/chat/completions");
    
    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini",
        "messages": [
          {"role": "system", "content": "You are a helpful fitness coach. Provide clear, actionable advice."},
          {"role": "user", "content": prompt}
        ],
        "max_tokens": 1000
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data['choices'][0]['message']['content'];
      return content.toString().trim();
    } else {
      throw Exception("Failed to generate response: ${response.body}");
    }
  }
}
