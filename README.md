# CampusFix

**Report it. Track it. Get it fixed.**

CampusFix is a Flutter Android app for Capital University of Science and Technology. Students and teachers report campus problems (Wi-Fi, furniture, washrooms, ACs, labs, electricity) with a photo and exact location, support existing reports with **Me Too**, and track each complaint from Pending to In Progress to Resolved. Admins (maintenance, IT and facility staff) manage all complaints from one dashboard.

CS4193 Mobile Application Development – Fall 2026
Group: Usman Sabwani (BCS233034), Abdul Rehman Ali (BCS233069), Maria Atif (BCS233140)

## Features
- Sign up with a verified university email; role (Student/Teacher) detected from the email
- Report an issue with title, category, block, room, description and photo
- Similar issue check before submitting, with **Me Too** support
- Status flow Pending → In Progress → Resolved with admin remarks and status history
- In-app notifications when a reported or supported complaint changes status
- Admin dashboard with live counts, status filters and sorting (most supported, newest, category)
- Edit and delete complaints, edit profile, swipe to delete notifications
- Data stored in Firebase (Authentication + Cloud Firestore), kept after app restart

## Screens (12)
Splash, Login, Sign Up, User Home, Report Issue, Similar Issues, My Complaints, Complaint Details, Admin Dashboard, Update Status, Notifications, Profile

## Project structure
```
lib/
  main.dart              App entry point and Firebase setup
  routes.dart            Named routes for all screens
  models/                AppUser, Complaint, StatusUpdate, AppNotification
  services/              AuthService, ComplaintService, NotificationService, ImageService
  screens/               12 screens
  widgets/               Reusable UI components (cards, buttons, text fields, chips)
  utils/                 Constants, colours, theme, validators, helpers
assets/images/           App logo
firestore.rules          Firestore security rules
```

## Database (Cloud Firestore)
| Collection | Data |
|---|---|
| `users` | name, email, role, department, phone, createdAt |
| `complaints` | title, category, block, room, description, photo, status, isFaculty, reportedBy, supporters, meTooCount, adminRemark, createdAt, updatedAt |
| `complaints/{id}/updates` | oldStatus, newStatus, remark, updatedBy, createdAt |
| `notifications` | userId, complaintId, title, message, status, isRead, createdAt |

## Run
See [SETUP.md](SETUP.md).
