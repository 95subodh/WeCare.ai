# WeCare.ai Admin Dashboard

Manager Admin Dashboard for the WeCare.ai SaaS Platform - built with React, TypeScript, and Material-UI.

## Features

### 🎯 Core Functionality
- **Employee Management**: Complete CRUD operations for caregivers and managers
- **Client Management**: Manage client profiles, admissions, and care assignments
- **Task Management**: Create, assign, and track care tasks with real-time updates
- **Business Intelligence**: Comprehensive analytics and performance dashboards

### 📊 Dashboard Components

#### Employee Management
- **Employee Directory**: View all employees with search and filter capabilities
- **Performance Tracking**: Monitor task completion rates and performance metrics
- **Role Management**: Assign roles (Caregiver/Manager) and manage permissions
- **Status Control**: Activate, deactivate, or suspend employee accounts

#### Client Management
- **Client Profiles**: Complete client information including medical details
- **Room Assignments**: Track client room numbers and bed management
- **Care Coordination**: Assign caregivers and monitor care delivery
- **Admission Tracking**: Manage admission dates and client status

#### Task Management
- **Task Creation**: Create tasks with multiple types (medication, meal, hygiene, etc.)
- **Priority System**: High, medium, low, and general priority levels
- **Assignment**: Assign tasks to specific caregivers
- **Status Tracking**: Real-time task status updates (pending, in_progress, completed, missed)

#### Business Intelligence
- **Task Analytics**: Completion trends and performance metrics over time
- **Employee Performance**: Individual and team performance dashboards
- **Task Distribution**: Visual breakdown of task types and statuses
- **Real-time Updates**: Live data updates and notifications

### 🛠️ Technical Stack

- **Frontend**: React 18 + TypeScript
- **UI Framework**: Material-UI (MUI) v5
- **Routing**: React Router v6
- **State Management**: React Context API
- **Charts**: Recharts for data visualization
- **Data Grid**: MUI X DataGrid for advanced table functionality
- **Authentication**: Firebase Authentication
- **Database**: Firebase Firestore
- **Build Tool**: Vite

### 📱 Responsive Design

- **Mobile-First**: Optimized for tablets and mobile devices
- **Desktop Experience**: Full-featured desktop interface
- **Accessibility**: WCAG compliant design
- **Dark/Light Theme**: Built-in theme switching

## Installation

### Prerequisites

- Node.js (version 16 or higher)
- npm or yarn package manager

### Setup Instructions

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd WeCare.ai/admin_dashboard
   ```

2. **Install dependencies**
   ```bash
   npm install
   # or
   yarn install
   ```

3. **Configure Firebase**
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Enable Authentication and Firestore
   - Update `src/services/firebase.ts` with your Firebase configuration
   - Set up security rules for data access

4. **Environment Variables**
   Create a `.env` file in the root directory:
   ```
   VITE_FIREBASE_API_KEY=your_api_key
   VITE_FIREBASE_AUTH_DOMAIN=your_auth_domain
   VITE_FIREBASE_PROJECT_ID=your_project_id
   VITE_FIREBASE_STORAGE_BUCKET=your_storage_bucket
   VITE_FIREBASE_MESSAGING_SENDER_ID=your_messaging_sender_id
   VITE_FIREBASE_APP_ID=your_app_id
   ```

5. **Start development server**
   ```bash
   npm run dev
   # or
   yarn dev
   ```

6. **Build for production**
   ```bash
   npm run build
   # or
   yarn build
   ```

## Project Structure

```
admin_dashboard/
├── src/
│   ├── components/          # Reusable UI components
│   │   ├── Layout.tsx      # Main layout with navigation
│   │   └── ProtectedRoute.tsx # Authentication wrapper
│   ├── contexts/           # React Context providers
│   │   ├── AuthContext.tsx # Authentication state
│   │   └── DashboardContext.tsx # Dashboard data state
│   ├── pages/              # Page components
│   │   ├── EmployeeManagement.tsx
│   │   ├── ClientManagement.tsx
│   │   ├── TaskManagement.tsx
│   │   ├── Analytics.tsx
│   │   └── Login.tsx
│   ├── services/           # Firebase services
│   │   └── firebase.ts     # Firebase configuration
│   ├── App.tsx             # Main app component
│   └── main.tsx            # Application entry point
├── public/                 # Static assets
├── index.html              # HTML template
├── package.json            # Dependencies and scripts
├── tsconfig.json           # TypeScript configuration
└── vite.config.ts          # Vite configuration
```

## Usage

### Authentication

The dashboard uses Firebase Authentication. Demo credentials:
- **Email**: `admin@wecare.ai`
- **Password**: `admin123`

### Navigation

The dashboard features a persistent sidebar navigation with:
- Employee Management
- Client Management
- Task Management
- Analytics

### Data Management

All data is stored in Firebase Firestore with the following collections:
- `employees` - Employee records
- `clients` - Client information
- `tasks` - Task assignments and tracking

### Real-time Updates

The dashboard supports real-time data updates through Firebase listeners, ensuring all managers see the latest information.

## Security

- **Authentication Required**: All routes require user authentication
- **Role-based Access**: Different permissions for managers and caregivers
- **Data Validation**: Input validation and sanitization
- **Firebase Rules**: Secure Firestore rules for data access

## Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## Development

### Code Style

- TypeScript for type safety
- ESLint for code linting
- Prettier for code formatting
- Component-based architecture

### Testing

- Unit tests with Jest
- Component testing with React Testing Library
- Integration tests for Firebase services

### Performance

- Lazy loading for routes
- Virtualization for long lists
- Optimized image handling
- Efficient state management

## Deployment

### Firebase Hosting

1. Install Firebase CLI:
   ```bash
   npm install -g firebase-tools
   ```

2. Login and initialize:
   ```bash
   firebase login
   firebase init hosting
   ```

3. Build and deploy:
   ```bash
   npm run build
   firebase deploy
   ```

### Other Platforms

The application can be deployed to any static hosting service:
- Vercel
- Netlify
- AWS Amplify
- GitHub Pages

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## Future Enhancements

- **Mobile App**: Native mobile applications
- **AI Integration**: Predictive analytics and recommendations
- **Voice Commands**: Hands-free operation for caregivers
- **Integration**: EHR and medical device integration
- **Advanced Analytics**: Machine learning insights