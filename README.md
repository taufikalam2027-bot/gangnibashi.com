# গাংনী বাসী.কম

একটি অরাজনৈতিক সংগঠনের ওয়েবসাইট।

## বর্তমান ফিচার
- বাংলা responsive landing page
- Supabase Auth দিয়ে Email/Password নিবন্ধন ও লগইন
- নতুন অ্যাকাউন্ট তৈরি হলে database trigger দিয়ে private profile তৈরি
- ব্যক্তিগত আবেদন ও রক্তের গ্রুপ শুধু সংশ্লিষ্ট ব্যবহারকারী দেখতে পারে
- প্রকাশ্য তালিকায় শুধু অনুমোদিত সদস্যের নাম ও পদবি
- পরিচালক/সভাপতি/সদস্য পদবি কর্তৃপক্ষের অনুমোদন ছাড়া কার্যকর হয় না

## Supabase চালু করার ধাপ

1. Supabase Dashboard-এ `gangni-bashi` project খুলুন।
2. **SQL Editor → New query** খুলুন।
3. এই repository-র `supabase/schema.sql` ফাইলের সম্পূর্ণ SQL কপি করে SQL Editor-এ paste করে **Run** চাপুন।
4. **Authentication → Providers → Email**-এ Email provider চালু আছে কি না দেখুন।
5. **Authentication → URL Configuration**-এ Site URL হিসেবে আপনার Vercel website URL দিন। Vercel preview URL ব্যবহার করলে সেটিও Redirect URLs-এ যোগ করুন।
6. Vercel-এ repository-র root directory deploy করুন। `index.html`-এ Supabase Project URL ও Publishable Key সংযুক্ত করা হয়েছে।

## আবেদন অনুমোদন

নতুন ব্যবহারকারী নিবন্ধন করলে `profiles` টেবিলে আবেদনটি `pending` অবস্থায় তৈরি হবে। ইমেইল verification চালু থাকলে ব্যবহারকারীকে আগে ইমেইল যাচাই করে লগইন করতে হবে।

কর্তৃপক্ষের অনুমোদনের জন্য Supabase Dashboard → **Table Editor → profiles**:

1. ব্যবহারকারীর আবেদন যাচাই করুন।
2. `status`-কে `approved` করুন।
3. `approved_role`-এ অনুমোদিত পদবি লিখুন: `সদস্য`, `পরিচালক`, অথবা `সভাপতি`।
4. এরপর **public_members** টেবিলে নতুন row যোগ করুন। শুধু `name` ও `approved_role` দিন। ব্যক্তিগত ইমেইল, পেশা বা রক্তের গ্রুপ এখানে দেবেন না।

আবেদন বাতিল হলে `profiles.status`-কে `rejected` করুন। ব্যবহারকারীরা নিজেদের পদবি বা অনুমোদনের অবস্থা পরিবর্তন করতে পারে না।

## নিরাপত্তা

- Browser-এ শুধু Supabase **Project URL** ও **Publishable Key** ব্যবহার করা হয়েছে।
- **Secret Key**, service role key বা Database Password কখনো `index.html`/GitHub-এ দেবেন না।
- `profiles`-এ Row Level Security (RLS) চালু; ব্যবহারকারী কেবল নিজের profile পড়তে পারে।
- `public_members`-এ কেবল প্রকাশের জন্য নির্ধারিত নাম ও অনুমোদিত পদবি রাখা হয়।
- পুরোনো `firestore.rules` ফাইলটি Firebase-এর legacy সেটআপের জন্য রাখা হয়েছে; বর্তমান website code Supabase ব্যবহার করে।

## গুরুত্বপূর্ণ

GitHub code update হলেই Vercel auto-deploy হয় যদি repository আগে থেকেই Vercel-এর সঙ্গে connected থাকে। Deployment status Vercel Dashboard-এ যাচাই করুন। Supabase SQL একবার Run না করা পর্যন্ত নিবন্ধন ও member directory সম্পূর্ণ কাজ করবে না.
