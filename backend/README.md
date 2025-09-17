# Smart School Server

This is the backend server for the Smart School application. It provides API endpoints for managing users, classes, and authentication with admin approval functionality.

## Project Structure

The server follows the MVC (Model-View-Controller) pattern:

```
server_side/
├── config/           # Configuration files
│   └── db.js         # Database connection
├── controllers/      # Business logic
│   ├── authController.js
│   ├── classController.js
│   └── userController.js
├── middleware/       # Middleware functions
│   ├── admin.js      # Admin role check
│   └── auth.js       # Authentication check
├── models/           # Database models
│   ├── Class.js
│   └── User.js
├── routes/           # API routes
│   ├── auth.js
│   ├── classes.js
│   └── users.js
├── .env              # Environment variables
├── .gitignore        # Git ignore file
├── package.json      # Project dependencies
├── README.md         # Project documentation
└── server.js         # Main server file
```

## Prerequisites

- Node.js (v14 or higher)
- MongoDB (running locally on port 27017)

## Installation

1. Clone the repository
2. Navigate to the server directory:
   ```
   cd server_side
   ```
3. Install dependencies:
   ```
   npm install
   ```
4. Create a `.env` file in the root directory with the following variables:
   ```
   PORT=5000
   MONGO_URI=mongodb://localhost:27017/smartSchoolDB
   JWT_SECRET=your_jwt_secret
   ```

## Running the Server

### Development Mode

To run the server in development mode with automatic restart on file changes:

```
npm run dev
```

### Production Mode

To run the server in production mode:

```
npm start
```

The server will start on port 5000 by default. You can change this by setting the PORT environment variable.

## API Endpoints

### Authentication

- `POST /api/auth/login` - Login and get token
- `GET /api/auth/me` - Get current user (requires token)

### Users

- `GET /api/users` - Get all users (admin only)
- `GET /api/users/:id` - Get user by ID (admin only)
- `POST /api/users` - Register a new user
- `PUT /api/users/:id` - Update user (admin only)
- `DELETE /api/users/:id` - Delete user (admin only)
- `PUT /api/users/approve/:id` - Approve user account (admin only)

### Classes

- `GET /api/classes` - Get all classes (authenticated users)
- `GET /api/classes/:id` - Get class by ID (authenticated users)
- `POST /api/classes` - Create a class (admin only)
- `PUT /api/classes/:id` - Update class (admin only)
- `DELETE /api/classes/:id` - Delete class (admin only)

## User Roles and Permissions

- **Admin**: Can manage all users, classes, and approve new user accounts
- **Teacher**: Can view classes they are assigned to
- **Student**: Can view their assigned class

## Database Models

### User

```javascript
{
  _id: ObjectId,
  role: "student" | "teacher" | "admin",
  name: String,
  email: String,
  password: String,
  education_code: String,
  class_id: ObjectId, // only for student
  class_ids: [ObjectId], // only for teacher
  subjects: [String], // only for teacher
  profile: {
    photo_url: String,
    phone: String
  },
  is_approved: Boolean,
  createdAt: Date
}
```

### Class

```javascript
{
  _id: ObjectId,
  name: String,
  grade: String,
  section: String,
  academic_year: String,
  subjects: [String],
  createdAt: Date
}
```
