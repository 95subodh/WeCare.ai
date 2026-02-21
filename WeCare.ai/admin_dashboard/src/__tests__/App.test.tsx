import React from 'react';
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import '@testing-library/jest-dom';
import App from '../App';
import { AuthProvider } from '../contexts/AuthContext';
import { DashboardProvider } from '../contexts/DashboardContext';

// Mock Firebase
jest.mock('../services/firebase', () => ({
  auth: {
    onAuthStateChanged: jest.fn(),
  },
}));

// Mock Firebase Auth
const mockAuth = {
  onAuthStateChanged: jest.fn(),
};

// Mock Firebase Firestore
const mockFirestore = {
  collection: jest.fn(),
  getDocs: jest.fn(),
  addDoc: jest.fn(),
  updateDoc: jest.fn(),
  deleteDoc: jest.fn(),
  doc: jest.fn(),
};

jest.mock('firebase/auth', () => ({
  onAuthStateChanged: () => mockAuth.onAuthStateChanged,
  signInWithEmailAndPassword: jest.fn(),
  signOut: jest.fn(),
}));

jest.mock('firebase/firestore', () => ({
  collection: () => mockFirestore.collection,
  getDocs: () => mockFirestore.getDocs,
  addDoc: () => mockFirestore.addDoc,
  updateDoc: () => mockFirestore.updateDoc,
  deleteDoc: () => mockFirestore.deleteDoc,
  doc: () => mockFirestore.doc,
}));

const renderWithProviders = (component: React.ReactElement) => {
  return render(
    <AuthProvider>
      <DashboardProvider>
        {component}
      </DashboardProvider>
    </AuthProvider>
  );
};

describe('App Component', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  test('renders login page when not authenticated', async () => {
    mockAuth.onAuthStateChanged.mockImplementation((callback) => {
      callback(null);
      return jest.fn();
    });

    renderWithProviders(<App />);

    await waitFor(() => {
      expect(screen.getByText('WeCare.ai Admin')).toBeInTheDocument();
    });
  });

  test('renders dashboard when authenticated', async () => {
    const mockUser = {
      uid: 'test-user-id',
      email: 'admin@wecare.ai',
    };

    mockAuth.onAuthStateChanged.mockImplementation((callback) => {
      callback(mockUser);
      return jest.fn();
    });

    renderWithProviders(<App />);

    await waitFor(() => {
      expect(screen.getByText('Employee Management')).toBeInTheDocument();
    });
  });
});