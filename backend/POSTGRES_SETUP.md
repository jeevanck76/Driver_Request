# PostgreSQL Setup Instructions

## Prerequisites

1. **Install PostgreSQL**
   - Download and install PostgreSQL from: https://www.postgresql.org/download/
   - During installation, remember the password you set for the `postgres` user
   - Default port is 5432

2. **Create Database**
   
   Open PostgreSQL command line (psql) or pgAdmin and run:
   ```sql
   CREATE DATABASE driver_app;
   ```

## Backend Setup

1. **Install Dependencies**
   ```bash
   cd backend
   npm install
   ```

2. **Configure Environment**
   
   Update the `.env` file with your PostgreSQL credentials:
   ```
   DATABASE_URL=postgres://postgres:YOUR_PASSWORD@localhost:5432/driver_app
   PORT=5000
   ```
   
   Replace `YOUR_PASSWORD` with your PostgreSQL password.

3. **Run Migrations**
   
   Create the database tables:
   ```bash
   npx sequelize-cli db:migrate
   ```

4. **Start the Server**
   ```bash
   npm start
   ```
   
   For development with auto-reload:
   ```bash
   npm run dev
   ```

## Verification

The server should start successfully and display:
```
PostgreSQL connected successfully
Database models synced
Server running on port 5000
```

Test the API:
- Open browser: http://localhost:5000
- You should see: `{"message":"Driver App Backend is running"}`

## Migration Notes

### What Changed

- **Database**: MongoDB → PostgreSQL
- **ORM**: Mongoose → Sequelize
- **Models**: Converted to Sequelize with proper relationships
- **Queries**: Updated to use Sequelize methods and operators

### Database Schema

**users table:**
- `id` (INTEGER, PRIMARY KEY, AUTO INCREMENT)
- `phone_number` (VARCHAR, UNIQUE)
- `name` (VARCHAR)
- `email` (VARCHAR)
- `dob` (VARCHAR)
- `is_profile_complete` (BOOLEAN)
- `created_at` (TIMESTAMP)
- `updated_at` (TIMESTAMP)

**ride_requests table:**
- `id` (INTEGER, PRIMARY KEY, AUTO INCREMENT)
- `user_id` (INTEGER, FOREIGN KEY → users.id)
- `phone_number` (VARCHAR)
- `pickup` (VARCHAR)
- `destination` (VARCHAR)
- `car_type` (VARCHAR)
- `notes` (TEXT)
- `status` (ENUM: pending, accepted, completed, cancelled)
- `created_at` (TIMESTAMP)
- `updated_at` (TIMESTAMP)

## Troubleshooting

**Connection Error:**
- Verify PostgreSQL is running
- Check credentials in `.env` file
- Ensure database `driver_app` exists

**Migration Error:**
- Delete migrations if needed: `npx sequelize-cli db:migrate:undo:all`
- Re-run migrations: `npx sequelize-cli db:migrate`

**Port Already in Use:**
- Change PORT in `.env` file
- Update Flutter app's API_CONSTANTS to match new port
