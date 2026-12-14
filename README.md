# গাংনী বাসী.কম

একটি অরাজনৈতিক সংগঠনের ওয়েবসাইট।

## বর্তমান ফিচার
- বাংলা responsive landing page
- সদস্য নিবন্ধন ও Email/Password login (Firebase Authentication)
- Firestore-এ আবেদন সংরক্ষণ
- সদস্য, পরিচালক ও সভাপতির প্রকাশ্য তালিকা
- পদবি কার্যকর হওয়ার আগে কর্তৃপক্ষের অনুমোদন
- ব্যক্তিগত আবেদন তথ্য ও রক্তের গ্রুপ আলাদা private collection-এ রাখা

## Firebase চালু করার ধাপ
1. Firebase Console-এ `gangni-bashi` প্রজেক্ট খুলুন।
2. **Authentication → Get started → Sign-in method → Email/Password** চালু করুন।
3. **Firestore Database → Rules**-এ এই repository-র `firestore.rules` ফাইলের সম্পূর্ণ নিয়ম paste করে **Publish** করুন।
4. Hosting হিসেবে Vercel-এ repository-র root directory deploy করুন।

## সদস্য অনুমোদনের পদ্ধতি
নতুন আবেদন `registrations/{uid}`-এ `status: pending` হিসেবে জমা হয়। ব্যবহারকারী নিজে নিজের পদবি অনুমোদন করতে পারে না।

কর্তৃপক্ষ Firebase Console-এর Firestore Data থেকে আবেদন যাচাই করে:
1. `registrations` collection-এর সংশ্লিষ্ট UID document খুলবেন।
2. আবেদন অনুমোদন করলে `status`-কে `approved` করবেন এবং `approvedRole`-এ অনুমোদিত পদবি লিখবেন।
3. একই UID দিয়ে `publicMembers` collection-এ একটি document তৈরি করবেন। এতে শুধু এই দুইটি field রাখবেন:
   - `name`: অনুমোদিত সদস্যের প্রকাশ্য নাম
   - `approvedRole`: `সদস্য`, `পরিচালক`, অথবা `সভাপতি`

`publicMembers`-এ ইমেইল, পেশা, রক্তের গ্রুপ, পাসওয়ার্ড বা অন্য ব্যক্তিগত তথ্য রাখবেন না। Firebase Console-এর project owner/admin হিসেবে করা পরিবর্তন Security Rules-এর client-side সীমাবদ্ধতা অতিক্রম করে।

## গুরুত্বপূর্ণ
Firebase Authentication Email/Password চালু এবং Firestore Rules publish না করা পর্যন্ত live registration কাজ করবে না। Firebase project permission/access সমস্যাটি আলাদাভাবে সমাধান করতে হবে।
