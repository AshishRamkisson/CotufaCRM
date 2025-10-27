# Cotufa CRM - Application Flow Guide

Visual guide to understanding how users navigate through the application.

## 🎯 User Journey Overview

```
Login Screen → Dashboard → Leads/Interactions → Lead Detail → Actions
     ↓            ↓              ↓                  ↓
  Sign Out    Navigation    Create/Edit         Share/Edit/Delete
```

## 📱 Detailed Screen Flows

### 1. Authentication Flow

```
┌─────────────────────┐
│   Login Screen      │
│                     │
│  [Cotufa CRM Logo]  │
│                     │
│  Sign in with       │
│    Google           │
│      [Button]       │
└─────────┬───────────┘
          │
          ↓ (Google OAuth)
          │
┌─────────┴───────────┐
│  Google Sign-In     │
│  - Select Account   │
│  - Grant Permissions│
└─────────┬───────────┘
          │
          ↓ (Success)
          │
┌─────────┴───────────┐
│   Dashboard         │
│   (Logged In)       │
└─────────────────────┘
```

### 2. Dashboard Navigation Flow

```
┌─────────────────────────────────────┐
│         Dashboard Screen            │
│  ┌───────────────────────────────┐  │
│  │   Follow-ups Tab (Default)    │  │
│  │                               │  │
│  │  • Interaction Cards          │  │
│  │  • Sorted by Follow-up Date   │  │
│  │  • Color-coded Priority       │  │
│  │  • Tap to View Lead           │  │
│  └───────────────────────────────┘  │
│                                     │
│  ┌─────────┬─────────┐              │
│  │Follow-ups│ Leads  │              │
│  │   (•)    │        │              │
│  └─────────┴─────────┘              │
└─────────────────────────────────────┘
         │                │
         │                │
         ↓                ↓
    (Interaction)    (Lead List)
         │                │
         └────────┬───────┘
                  ↓
          ┌───────────────┐
          │  Lead Detail  │
          └───────────────┘
```

### 3. Lead Management Flow

```
┌─────────────────────────────────────┐
│         Leads List Screen           │
│                                     │
│  [All] [New] [Ongoing] [Closed Hit] │
│        [Closed Miss]                │
│  ────────────────────────────────   │
│  ┌─────────────────────────────┐   │
│  │  Lead Card                  │   │
│  │  • Company Name             │   │
│  │  • Contact Name             │   │
│  │  • Status Badge             │   │
│  │  • Description Preview      │   │
│  └─────────────────────────────┘   │
│                                     │
│          [+ New Lead]               │
└─────────────────────────────────────┘
         │              │
         │              │
    (Tap Card)    (Tap Button)
         │              │
         ↓              ↓
  ┌─────────────┐  ┌─────────────┐
  │Lead Detail  │  │Create Lead  │
  │  Screen     │  │   Screen    │
  └─────────────┘  └─────────────┘
```

### 4. Create Lead Flow

```
┌─────────────────────────────────────┐
│      Create Lead Screen             │
│                                     │
│  Company Name:    [____________]    │
│  Contact Name:    [____________]    │
│  Description:     [____________]    │
│                   [____________]    │
│                   [____________]    │
│  Status:          [▼ New       ]    │
│  Date:            [📅 Today    ]    │
│                                     │
│         [Create Lead Button]        │
└─────────────────────────────────────┘
                  │
                  ↓ (Submit)
                  │
         ┌────────┴────────┐
         │ Validation OK?  │
         └────────┬────────┘
            Yes   │   No
                  │    └──→ Show Errors
                  ↓
         ┌────────────────┐
         │ Save to        │
         │ Firestore      │
         └────────┬────────┘
                  │
                  ↓
         ┌────────────────┐
         │ Success!       │
         │ Navigate Back  │
         └────────────────┘
```

### 5. Lead Detail & Interaction Flow

```
┌─────────────────────────────────────┐
│      Lead Detail Screen             │
│                                     │
│  ┌─────────────────────────────┐   │
│  │  Lead Information Card      │   │
│  │  • Company                  │   │
│  │  • Contact                  │   │
│  │  • Description              │   │
│  │  • Status                   │   │
│  │  • Date                     │   │
│  │  • Owner                    │   │
│  └─────────────────────────────┘   │
│                                     │
│  Interactions          [+ Add]      │
│  ─────────────────────────────      │
│  ┌─────────────────────────────┐   │
│  │ Interaction Card            │   │
│  │ • Subject                   │   │
│  │ • Notes Preview             │   │
│  │ • Follow-up Date            │   │
│  │ • Created By                │   │
│  └─────────────────────────────┘   │
│                                     │
│  [Edit] [Share] [Delete]            │
└─────────────────────────────────────┘
         │        │        │
         │        │        └──→ Delete Confirmation
         │        │
         │        └──→ Share Dialog
         │             ┌──────────────────┐
         │             │ Enter Email:     │
         │             │ [______________] │
         │             │ [Cancel] [Share] │
         │             └──────────────────┘
         │
         └──→ Edit Lead Screen
```

### 6. Add Interaction Flow

```
┌─────────────────────────────────────┐
│   Create Interaction Screen         │
│                                     │
│  ┌─────────────────────────────┐   │
│  │  Lead Context Card          │   │
│  │  Company Name               │   │
│  │  Contact Name               │   │
│  └─────────────────────────────┘   │
│                                     │
│  Subject:         [____________]    │
│                                     │
│  Notes:           [____________]    │
│                   [____________]    │
│                   [____________]    │
│                   [____________]    │
│                                     │
│  Follow-up Date:  [📅 Tomorrow ]    │
│                                     │
│       [Add Interaction Button]      │
└─────────────────────────────────────┘
                  │
                  ↓ (Submit)
                  │
         ┌────────┴────────┐
         │ Save to         │
         │ Firestore       │
         └────────┬────────┘
                  │
                  ↓
         ┌────────────────┐
         │ Success!       │
         │ Show in        │
         │ Dashboard      │
         └────────────────┘
```

### 7. Dashboard Follow-up Flow

```
┌─────────────────────────────────────┐
│     Dashboard (Follow-ups Tab)      │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ [OVERDUE] Interaction        │   │
│  │ Subject: Follow-up call     │   │
│  │ Notes: Discuss pricing...   │   │
│  │ Created by: user@email.com  │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ [TODAY] Interaction          │   │
│  │ Subject: Send proposal      │   │
│  │ Notes: Updated deck ready   │   │
│  │ Created by: user@email.com  │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ [IN 2 DAYS] Interaction     │   │
│  │ Subject: Check-in meeting   │   │
│  │ Notes: Quarterly review     │   │
│  │ Created by: team@email.com  │   │
│  └─────────────────────────────┘   │
└─────────────────────────────────────┘
         │
         ↓ (Tap Any Card)
         │
┌────────┴─────────────────────────────┐
│      Lead Detail Screen              │
│  (Auto-scrolls to latest interaction)│
└──────────────────────────────────────┘
```

## 🎨 UI Components Hierarchy

```
CotufaCrmApp (MaterialApp)
    │
    └── AuthWrapper (StreamBuilder)
            │
            ├── LoginScreen (No auth)
            │       │
            │       └── Google Sign-In Button
            │
            └── DashboardScreen (Authenticated)
                    │
                    ├── AppBar
                    │     ├── Title
                    │     └── Account Icon
                    │
                    ├── Body (Tab-based)
                    │     │
                    │     ├── Follow-ups Tab
                    │     │     └── StreamBuilder<Interactions>
                    │     │           └── InteractionCard List
                    │     │
                    │     └── Leads Tab
                    │           └── LeadsListScreen
                    │                 ├── Filter Chips
                    │                 ├── StreamBuilder<Leads>
                    │                 │     └── LeadCard List
                    │                 └── FloatingActionButton
                    │
                    └── BottomNavigationBar
```

## 🔄 Data Flow

### Real-time Updates

```
Firestore Database
       │
       ↓ (Stream)
  StreamBuilder
       │
       ↓ (Rebuild)
   UI Update
       │
       ↓ (Display)
  User Sees Data
```

### User Actions

```
User Interaction
       │
       ↓
  Form Validation
       │
       ↓ (Valid)
  Service Call
       │
       ↓
Firestore Write
       │
       ↓ (Success)
  UI Feedback
       │
       ↓
 Navigate Back
       │
       ↓
 Stream Updates
       │
       ↓
UI Auto-refreshes
```

## 🎯 Key User Paths

### Path 1: Create Lead and Add Interaction
```
1. Login with Google
2. Tap "Leads" tab
3. Tap "+ New Lead"
4. Fill form → Create
5. Tap on new lead
6. Tap "+ Add" (Interactions)
7. Fill interaction form → Add
8. Return to Dashboard
9. See interaction in Follow-ups
```

### Path 2: Follow-up on Interaction
```
1. Open Dashboard (Follow-ups tab)
2. See upcoming/overdue interactions
3. Tap interaction card
4. View lead details
5. Add new interaction with update
6. Return to dashboard
7. See updated follow-up
```

### Path 3: Share Lead with Team
```
1. Navigate to Leads tab
2. Tap lead to share
3. Tap Share icon
4. Enter teammate's email
5. Tap Share
6. See shared indicator
7. Teammate receives access
8. Both can add interactions
```

### Path 4: Track Lead Progress
```
1. Create lead with "New" status
2. Add initial contact interaction
3. Update lead status to "Ongoing"
4. Add multiple interactions
5. Update status to "Closed Hit"
6. Review interaction history
```

## 📊 State Management Flow

```
┌─────────────────┐
│  User Action    │
└────────┬────────┘
         │
         ↓
┌────────────────────┐
│  Service Method    │
│  (auth/firestore)  │
└────────┬───────────┘
         │
         ↓
┌────────────────────┐
│  Firebase Backend  │
└────────┬───────────┘
         │
         ↓
┌────────────────────┐
│  Stream Emits      │
│  New Data          │
└────────┬───────────┘
         │
         ↓
┌────────────────────┐
│  StreamBuilder     │
│  Rebuilds Widget   │
└────────┬───────────┘
         │
         ↓
┌────────────────────┐
│  UI Updates        │
│  Automatically     │
└────────────────────┘
```

## 🔐 Permission Flow

```
Lead Owner
    │
    ├─→ Create Lead
    ├─→ Edit Lead
    ├─→ Delete Lead
    ├─→ Share Lead
    ├─→ Remove Shares
    ├─→ Add Interactions
    └─→ View All

Shared User
    │
    ├─→ View Lead (Read-only)
    ├─→ Add Interactions
    └─→ View Interactions

Any User
    │
    └─→ View Own Dashboard
        (Owned + Shared Leads)
```

## 📱 Mobile Gestures

```
Tap          → Select/Open
Scroll       → Navigate list
Pull Down    → Refresh data
Swipe        → (None - kept simple)
Long Press   → (None - using explicit buttons)
```

## 🎯 Navigation Patterns

### Primary Navigation
- **Bottom Nav Bar** - Main feature switching
- **Back Button** - Return to previous screen
- **Tap Cards** - Open detail views

### Secondary Navigation
- **Action Buttons** - Create/Edit/Delete
- **Menu Items** - Account, Sign Out
- **Dialog Actions** - Confirm/Cancel

## 💡 User Feedback Mechanisms

```
Action          → Feedback Type
─────────────────────────────────
Loading         → Progress Indicator
Success         → Snackbar Message
Error           → Snackbar + Error Dialog
Empty State     → Helpful Message
Form Error      → Inline Validation
Confirmation    → Dialog Prompt
```

---

**This flow guide helps developers and users understand the complete application navigation and interaction patterns.**
