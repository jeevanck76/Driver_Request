# Fix: Connection Limit -1 Error

## Problem
The `postgres` user has a connection limit set to -1, which means it cannot make any connections.

## Solution: Change Connection Limit in pgAdmin

1. **Open pgAdmin 4**
2. **Connect to PostgreSQL 18**
3. **Expand "Login/Group Roles"**
4. **Right-click on "postgres"** → **Properties**
5. **Go to "Definition" tab**
6. **Find "Connection limit"** field
7. **Change from `-1` to `100`** (or any positive number, or leave blank for unlimited)
8. **Click "Save"**

## Alternative: Use SQL Command

You can also run this SQL command in pgAdmin's Query Tool:

```sql
ALTER USER postgres CONNECTION LIMIT 100;
```

Or for unlimited connections:

```sql
ALTER USER postgres CONNECTION LIMIT -1;
-- Wait, -1 means disabled. Use this instead:
ALTER USER postgres CONNECTION LIMIT 0;  -- 0 means no limit
```

## After Fixing

Test the connection:
```powershell
cd c:\Users\Dell\.gemini\antigravity\scratch\driver_request_user\backend
node test-connection.js
```

If you see ✅, start the server:
```powershell
npm start
```
