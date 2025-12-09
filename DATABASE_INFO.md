# Database Information

## Database File Location

The SQLite database file `ereferral.db` is stored in the app's private data directory:

### Android
```
/data/data/com.your.package.name/databases/ereferral.db
```

To access on Android device:
1. Enable Developer Options on your device
2. Enable USB Debugging
3. Use Android Studio's Device File Explorer
4. Navigate to: `/data/data/[your.package.name]/databases/`
5. Look for `ereferral.db`

### iOS
```
/var/mobile/Containers/Data/Application/[APP_ID]/Library/databases/ereferral.db
```

To access on iOS device:
1. Use Xcode's Device Window
2. Navigate to the app's container
3. Look in `Library/databases/` folder

## Database Tables

The database now includes the following tables:

### 1. **users**
- Stores user authentication and profile information
- Fields: `id`, `name`, `email`, `password`, `role`

### 2. **patients**
- Stores patient medical records
- Fields: `id`, `fullName`, `age`, `gender`, `phoneNumber`, `email`, `address`, `emergencyContact`, `emergencyPhone`, `medicalHistory`, `allergies`, `currentMedications`, `bloodType`, `dateOfBirth`, `createdAt`, `updatedAt`, `isActive`

### 3. **facilities**
- Stores healthcare facility information
- Fields: `id`, `name`, `type`, `location`, `contactNumber`, `email`, `status`, `bedCount`, `capacityUtilization`, `departments`, `services`, `notes`, `attachments`, `history`, `createdAt`, `lastUpdated`

### 4. **referrals**
- Stores referral records between facilities
- Fields: `id`, `patientId`, `patientName`, `fromFacilityId`, `fromFacilityName`, `toFacilityId`, `toFacilityName`, `status`, `reason`, `priority`, `referralType`, `diagnosis`, `treatmentHistory`, `notes`, `symptoms`, `medicationList`, `department`, `referredBy`, `referredByRole`, `scheduledDate`, `appointmentNote`, `attachments`, `history`, `isUrgent`, `createdAt`, `updatedAt`
- Foreign Keys: `patientId` → `patients(id)`, `fromFacilityId` → `facilities(id)`, `toFacilityId` → `facilities(id)`

### 5. **healthcare_professionals**
- Stores healthcare worker information
- Fields: `id`, `name`, `role`, `email`, `phoneNumber`, `facilityId`, `department`, `specialization`, `licenseNumber`, `isActive`, `lastActive`, `experienceYears`, `avatarUrl`, `permissions`, `createdAt`, `updatedAt`
- Foreign Key: `facilityId` → `facilities(id)`

### 6. **notifications**
- Stores app notifications
- Fields: `id`, `title`, `message`, `timestamp`, `isRead`, `referralData`

## Database Indexes

The following indexes are created for better query performance:
- `idx_referrals_patient` - Index on referrals.patientId
- `idx_referrals_from_facility` - Index on referrals.fromFacilityId
- `idx_referrals_to_facility` - Index on referrals.toFacilityId
- `idx_referrals_status` - Index on referrals.status
- `idx_healthcare_facility` - Index on healthcare_professionals.facilityId
- `idx_notifications_read` - Index on notifications.isRead

## Viewing the Database

### ⚡ EASIEST METHOD: Export from App (Recommended)
1. Open the app on your device
2. Go to **Settings** screen
3. Tap **"Export Database"** button
4. The database will be saved to your **Downloads** folder
5. Access it from your device's file manager or connect to computer

### Using SQLite Browser Tools:
1. **DB Browser for SQLite** (Free, cross-platform)
   - Download from: https://sqlitebrowser.org/
   - Copy the database file from your device to your computer
   - Open it with DB Browser

### ⚡ FAST METHOD: ADB Commands (If Device Explorer is Slow)

**Step 1: Find your app's package name**
```bash
adb shell pm list packages | grep referral
```
This will show something like: `package:com.example.e_referral_new`

**Step 2: Pull the database directly (FAST - no Device Explorer needed)**
```bash
# Replace com.example.e_referral_new with your actual package name
adb pull /data/data/com.example.e_referral_new/databases/ereferral.db ./ereferral_backup.db
```

**Step 3: View the database**
- Open the downloaded `ereferral_backup.db` file with DB Browser for SQLite

**Alternative: Pull to specific location**
```bash
adb pull /data/data/com.example.e_referral_new/databases/ereferral.db C:\Users\YourName\Desktop\ereferral.db
```

**If you get "permission denied" error:**
```bash
# First, get root access (requires rooted device)
adb root
adb pull /data/data/com.example.e_referral_new/databases/ereferral.db
```

**Or use the exported file from Downloads folder:**
```bash
# After exporting from app, pull from Downloads
adb pull /storage/emulated/0/Download/ereferral_backup_*.db
```

### Android Studio Device File Explorer (If it's not busy)
- View → Tool Windows → Device File Explorer
- Navigate to the database location
- Right-click → Save As to download the file
- **Note**: This can be slow if the device has many files. Use ADB commands instead.

## Database Version

Current database version: **2**

The database will automatically upgrade from version 1 to version 2 when you run the app, creating all the new tables.

