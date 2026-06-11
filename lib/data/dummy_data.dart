// ignore_for_file: constant_identifier_names

final List<Map<String, dynamic>> hostels = [
  {
    "name": "Kathmandu Student Hostel",
    "location": "Kathmandu",
    "price": "Rs. 8,000 / month",
    "beds": "Full",
    "gender": "Co-Ed",
    "rating": "4.5",
    "image":
    "https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=800",
    "description":
    "Comfortable hostel with clean rooms, Wi-Fi, food, laundry and peaceful environment for students.",
    "facilities": ["Wi-Fi", "Food", "Laundry", "Security"],
  },
  {
    "name": "Pokhara Boys Hostel",
    "location": "Pokhara",
    "price": "Rs. 9,000 / month",
    "beds": "7 rooms",
    "gender": "Male",
    "rating": "4.7",
    "image":
    "https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800",
    "description":
    "Affordable boys hostel near college area with good food and study-friendly environment.",
    "facilities": ["Wi-Fi", "Food", "Parking", "Water"],
  },
  {
    "name": "Peace Girls Hostel",
    "location": "Lalitpur",
    "price": "Rs. 9,500 / month",
    "beds": "4 rooms",
    "gender": "Female",
    "rating": "4.6",
    "image":
    "https://images.unsplash.com/photo-1560185007-c5ca9d2c014d?w=800",
    "description":
    "Safe girls hostel with security, clean rooms and peaceful living environment.",
    "facilities": ["Wi-Fi", "Food", "Security", "Study Room"],
  },
  {
    "name": "Chitwan Hostel Home",
    "location": "Chitwan",
    "price": "Rs. 7,500 / month",
    "beds": "1 room",
    "gender": "Co-Ed",
    "rating": "4.3",
    "image":
    "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800",
    "description":
    "Budget-friendly hostel suitable for students and working people.",
    "facilities": ["Food", "Water", "Shared Room", "Laundry"],
  },
];

final List<Map<String, String>> myBookings = [
  {
    "hostel": "Kathmandu Student Hostel",
    "date": "2081/02/15",
    "status": "Pending",
    "duration": "3 months",
    "amount": "Rs. 8,000 / month",
    "checkIn": "2081/03/01",
    "roomType": "Sharing",
  },
  {
    "hostel": "Peace Girls Hostel",
    "date": "2081/02/10",
    "status": "Accepted",
    "duration": "6 months",
    "amount": "Rs. 9,500 / month",
    "checkIn": "2081/02/15",
    "roomType": "Single",
  },
  {
    "hostel": "Pokhara Boys Hostel",
    "date": "2081/01/20",
    "status": "Rejected",
    "duration": "1 month",
    "amount": "Rs. 9,000 / month",
    "checkIn": "2081/02/01",
    "roomType": "Sharing",
  },
];

final List<Map<String, String>> ownerBookingRequests = [
  {
    "student": "Ram Sharma",
    "hostel": "Kathmandu Student Hostel",
    "date": "2081/02/15",
    "status": "Pending",
    "phone": "9800011111",
    "duration": "3 months",
    "roomType": "Sharing",
  },
  {
    "student": "Sita Thapa",
    "hostel": "Peace Girls Hostel",
    "date": "2081/02/18",
    "status": "Pending",
    "phone": "9800022222",
    "duration": "6 months",
    "roomType": "Single",
  },
  {
    "student": "Hari Bhandari",
    "hostel": "Kathmandu Student Hostel",
    "date": "2081/01/28",
    "status": "Accepted",
    "phone": "9800033333",
    "duration": "2 months",
    "roomType": "Sharing",
  },
];

final List<String> notifications = [
  "Your booking request is pending.",
  "Peace Girls Hostel accepted your booking.",
  "New hostel added near Kathmandu.",
  "Complete your KYC to unlock all features.",
  "Reminder: Your check-in at Peace Girls Hostel is in 5 days.",
];

final List<Map<String, dynamic>> demoReviews = [
  {
    "hostel": "Kathmandu Student Hostel",
    "name": "Aarav Shrestha",
    "rating": 5,
    "title": "Best student hostel in Kathmandu!",
    "comment":
        "I've been staying here for 6 months and it's been a great experience. The rooms are clean, food is decent and the Wi-Fi works well for online classes.",
    "like": "Clean rooms and reliable Wi-Fi",
    "date": "2081/01/10",
  },
  {
    "hostel": "Kathmandu Student Hostel",
    "name": "Priya Maharjan",
    "rating": 4,
    "title": "Good value for money",
    "comment":
        "Overall a comfortable stay. The food could be improved but everything else is good. Security is great.",
    "like": "Security and location",
    "date": "2081/01/25",
  },
  {
    "hostel": "Peace Girls Hostel",
    "name": "Sita Thapa",
    "rating": 5,
    "title": "Very safe and peaceful",
    "comment":
        "As a girl staying away from home, security was my top concern. This hostel exceeded my expectations. The wardens are very caring.",
    "like": "Security and staff behavior",
    "date": "2081/02/05",
  },
  {
    "hostel": "Peace Girls Hostel",
    "name": "Nisha Karki",
    "rating": 4,
    "title": "Would recommend to friends",
    "comment":
        "Clean rooms, good food and a study-friendly environment. The Study Room is a huge plus. Slight noise from the road at night.",
    "like": "Study room facility",
    "date": "2081/02/08",
  },
  {
    "hostel": "Pokhara Boys Hostel",
    "name": "Bikash Gurung",
    "rating": 5,
    "title": "Great location near campus",
    "comment":
        "Perfect for students at the nearby campus. The owner is very friendly and the food is homemade and tasty.",
    "like": "Food quality and friendly owner",
    "date": "2081/01/18",
  },
  {
    "hostel": "Chitwan Hostel Home",
    "name": "Roshan KC",
    "rating": 4,
    "title": "Budget-friendly and comfortable",
    "comment":
        "Great option for students on a tight budget. Basic amenities are all covered. The laundry service is convenient.",
    "like": "Affordable pricing",
    "date": "2081/01/30",
  },
];