# Healthy Living Backend API

Backend API for the Healthy Living mobile application.

## Setup

1. Install dependencies:
```bash
npm install
```

2. Create a `.env` file based on `.env.example`:
```bash
cp .env.example .env
```

3. Update `.env` with your configuration:
- `MONGODB_URI`: MongoDB connection string
- `JWT_SECRET`: Secret key for JWT tokens
- `PORT`: Server port (default: 3000)

4. Make sure MongoDB is running

5. Start the server:
```bash
# Development mode (with auto-reload)
npm run dev

# Production mode
npm start
```

## API Endpoints

### Authentication
- `POST /api/auth/signup` - Create new user
- `POST /api/auth/signin` - Sign in user

### User
- `GET /api/user/profile` - Get user profile (requires auth)
- `PUT /api/user/profile` - Update user profile (requires auth)

### Nutrition
- `POST /api/nutrition/sync` - Sync nutrition data (requires auth)
- `GET /api/nutrition/history` - Get nutrition history (requires auth)

### Fitness
- `POST /api/fitness/sync` - Sync fitness data (requires auth)
- `GET /api/fitness/history` - Get fitness history (requires auth)

### Sleep
- `POST /api/sleep/sync` - Sync sleep data (requires auth)
- `GET /api/sleep/history` - Get sleep history (requires auth)

### Sync All
- `POST /api/sync/all` - Sync all data at once (requires auth)
- `GET /api/sync/all` - Get all user data (requires auth)

## Authentication

All protected endpoints require a JWT token in the Authorization header:
```
Authorization: Bearer <token>
```

Tokens are returned on signup/signin and expire after 7 days (configurable).

