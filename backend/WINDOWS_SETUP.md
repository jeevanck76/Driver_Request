# PostgreSQL Setup Guide for Windows

## Step 1: Add PostgreSQL to PATH (Optional but Recommended)

1. Find your PostgreSQL installation directory (usually `C:\Program Files\PostgreSQL\16\bin` or `C:\Program Files\PostgreSQL\17\bin`)
2. Add it to your system PATH:
   - Press `Win + X` and select "System"
   - Click "Advanced system settings"
   - Click "Environment Variables"
   - Under "System variables", find "Path" and click "Edit"
   - Click "New" and add: `C:\Program Files\PostgreSQL\16\bin` (adjust version number)
   - Click OK on all dialogs
   - **Restart your terminal/PowerShell**

## Step 2: Create Database Using pgAdmin

Since psql is not in PATH, use pgAdmin (installed with PostgreSQL):

1. **Open pgAdmin 4** from Start Menu
2. **Connect to PostgreSQL**:
   - Expand "Servers" in the left panel
   - Click on "PostgreSQL 16" (or your version)
   - Enter the password you set during installation
3. **Create Database**:
   - Right-click on "Databases"
   - Select "Create" → "Database"
   - Database name: `driver_app`
   - Click "Save"

## Step 3: Update Backend Configuration

The `.env` file has been updated with default credentials:
```
DATABASE_URL=postgres://postgres:postgres@localhost:5432/driver_app
```

**IMPORTANT**: If you set a different password during PostgreSQL installation, update the `.env` file:
```
DATABASE_URL=postgres://postgres:YOUR_PASSWORD@localhost:5432/driver_app
```

## Step 4: Install Backend Dependencies

Open a new PowerShell/Terminal window and run:
```powershell
cd c:\Users\Dell\.gemini\antigravity\scratch\driver_request_user\backend
npm install
```

## Step 5: Run Database Migrations

After dependencies are installed:
```powershell
npx sequelize-cli db:migrate
```

This will create the `users` and `ride_requests` tables.

## Step 6: Start the Backend Server

```powershell
npm start
```

You should see:
```
PostgreSQL connected successfully
Database models synced
Server running on port 5000
```

## Step 7: Test the API

Open your browser and go to:
```
http://localhost:5000
```

You should see:
```json
{"message": "Driver App Backend is running"}
```

## Troubleshooting

### "password authentication failed"
- Update the password in `.env` file to match your PostgreSQL password

### "database does not exist"
- Make sure you created the `driver_app` database in pgAdmin

### "npm: command not found"
- Make sure Node.js is installed and in your PATH

### Port 5000 already in use
- Change the PORT in `.env` to another port (e.g., 5001)
- Update your Flutter app's API constants accordingly
