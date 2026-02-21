import React, { createContext, useContext, useState, useEffect, ReactNode } from 'react';
import { collection, getDocs, addDoc, updateDoc, deleteDoc, doc, query, where } from 'firebase/firestore';
import { db } from '../services/firebase';

interface Employee {
  id: string;
  name: string;
  email: string;
  role: 'Manager' | 'Caregiver';
  status: 'Active' | 'Inactive' | 'Suspended';
  tasksCompleted: number;
  tasksTotal: number;
  lastLogin: string;
  performanceScore: number;
}

interface Client {
  id: string;
  name: string;
  roomNumber: string;
  primaryDiagnosis: string;
  secondaryDiagnosis: string;
  assignedCaregiver: string;
  admissionDate: string;
  status: 'Active' | 'Discharged' | 'Pending';
}

interface Task {
  id: string;
  title: string;
  description: string;
  type: 'medication' | 'meal' | 'hygiene' | 'exercise' | 'companionship' | 'medical_appointment' | 'shopping';
  priority: 'high' | 'medium' | 'low' | 'general';
  status: 'pending' | 'in_progress' | 'completed' | 'missed';
  assignedTo: string;
  clientId: string;
  scheduledTime: string;
  completedTime?: string;
  createdAt: string;
}

interface DashboardContextType {
  employees: Employee[];
  clients: Client[];
  tasks: Task[];
  loading: boolean;
  fetchEmployees: () => Promise<void>;
  fetchClients: () => Promise<void>;
  fetchTasks: () => Promise<void>;
  addEmployee: (employee: Omit<Employee, 'id' | 'tasksCompleted' | 'tasksTotal' | 'lastLogin' | 'performanceScore'>) => Promise<void>;
  updateEmployee: (id: string, employee: Partial<Employee>) => Promise<void>;
  deleteEmployee: (id: string) => Promise<void>;
  addClient: (client: Omit<Client, 'id'>) => Promise<void>;
  updateClient: (id: string, client: Partial<Client>) => Promise<void>;
  deleteClient: (id: string) => Promise<void>;
  addTask: (task: Omit<Task, 'id' | 'status' | 'createdAt'>) => Promise<void>;
  updateTask: (id: string, task: Partial<Task>) => Promise<void>;
  deleteTask: (id: string) => Promise<void>;
}

const DashboardContext = createContext<DashboardContextType | undefined>(undefined);

export const useDashboard = () => {
  const context = useContext(DashboardContext);
  if (context === undefined) {
    throw new Error('useDashboard must be used within a DashboardProvider');
  }
  return context;
};

interface DashboardProviderProps {
  children: ReactNode;
}

export const DashboardProvider: React.FC<DashboardProviderProps> = ({ children }) => {
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [clients, setClients] = useState<Client[]>([]);
  const [tasks, setTasks] = useState<Task[]>([]);
  const [loading, setLoading] = useState(false);

  const fetchEmployees = async () => {
    setLoading(true);
    try {
      const snapshot = await getDocs(collection(db, 'employees'));
      const employeeList: Employee[] = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      } as Employee));
      setEmployees(employeeList);
    } catch (error) {
      console.error('Error fetching employees:', error);
    } finally {
      setLoading(false);
    }
  };

  const fetchClients = async () => {
    setLoading(true);
    try {
      const snapshot = await getDocs(collection(db, 'clients'));
      const clientList: Client[] = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      } as Client));
      setClients(clientList);
    } catch (error) {
      console.error('Error fetching clients:', error);
    } finally {
      setLoading(false);
    }
  };

  const fetchTasks = async () => {
    setLoading(true);
    try {
      const snapshot = await getDocs(collection(db, 'tasks'));
      const taskList: Task[] = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      } as Task));
      setTasks(taskList);
    } catch (error) {
      console.error('Error fetching tasks:', error);
    } finally {
      setLoading(false);
    }
  };

  const addEmployee = async (employeeData: Omit<Employee, 'id' | 'tasksCompleted' | 'tasksTotal' | 'lastLogin' | 'performanceScore'>) => {
    try {
      const docRef = await addDoc(collection(db, 'employees'), {
        ...employeeData,
        tasksCompleted: 0,
        tasksTotal: 0,
        lastLogin: new Date().toISOString(),
        performanceScore: 0,
      });
      await fetchEmployees();
    } catch (error) {
      console.error('Error adding employee:', error);
      throw error;
    }
  };

  const updateEmployee = async (id: string, employeeData: Partial<Employee>) => {
    try {
      await updateDoc(doc(db, 'employees', id), employeeData);
      await fetchEmployees();
    } catch (error) {
      console.error('Error updating employee:', error);
      throw error;
    }
  };

  const deleteEmployee = async (id: string) => {
    try {
      await deleteDoc(doc(db, 'employees', id));
      await fetchEmployees();
    } catch (error) {
      console.error('Error deleting employee:', error);
      throw error;
    }
  };

  const addClient = async (clientData: Omit<Client, 'id'>) => {
    try {
      await addDoc(collection(db, 'clients'), clientData);
      await fetchClients();
    } catch (error) {
      console.error('Error adding client:', error);
      throw error;
    }
  };

  const updateClient = async (id: string, clientData: Partial<Client>) => {
    try {
      await updateDoc(doc(db, 'clients', id), clientData);
      await fetchClients();
    } catch (error) {
      console.error('Error updating client:', error);
      throw error;
    }
  };

  const deleteClient = async (id: string) => {
    try {
      await deleteDoc(doc(db, 'clients', id));
      await fetchClients();
    } catch (error) {
      console.error('Error deleting client:', error);
      throw error;
    }
  };

  const addTask = async (taskData: Omit<Task, 'id' | 'status' | 'createdAt'>) => {
    try {
      await addDoc(collection(db, 'tasks'), {
        ...taskData,
        status: 'pending',
        createdAt: new Date().toISOString(),
      });
      await fetchTasks();
    } catch (error) {
      console.error('Error adding task:', error);
      throw error;
    }
  };

  const updateTask = async (id: string, taskData: Partial<Task>) => {
    try {
      await updateDoc(doc(db, 'tasks', id), taskData);
      await fetchTasks();
    } catch (error) {
      console.error('Error updating task:', error);
      throw error;
    }
  };

  const deleteTask = async (id: string) => {
    try {
      await deleteDoc(doc(db, 'tasks', id));
      await fetchTasks();
    } catch (error) {
      console.error('Error deleting task:', error);
      throw error;
    }
  };

  const value = {
    employees,
    clients,
    tasks,
    loading,
    fetchEmployees,
    fetchClients,
    fetchTasks,
    addEmployee,
    updateEmployee,
    deleteEmployee,
    addClient,
    updateClient,
    deleteClient,
    addTask,
    updateTask,
    deleteTask,
  };

  return (
    <DashboardContext.Provider value={value}>
      {children}
    </DashboardContext.Provider>
  );
};