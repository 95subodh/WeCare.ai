import React, { useState, useEffect } from 'react';
import {
  Box,
  Typography,
  Grid,
  Card,
  CardContent,
  CardHeader,
  Chip,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  TextField,
  Button,
  IconButton,
  Paper,
} from '@mui/material';
import {
  Refresh as RefreshIcon,
  TrendingUp as TrendingUpIcon,
  Assignment as AssignmentIcon,
  People as PeopleIcon,
  Person as PersonIcon,
} from '@mui/icons-material';
import { LineChart, Line, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer, PieChart, Pie, Cell } from 'recharts';
import { useAuth } from '../contexts/AuthContext';
import { useDashboard } from '../contexts/DashboardContext';

interface AnalyticsData {
  date: string;
  tasksCompleted: number;
  tasksPending: number;
  tasksMissed: number;
  newClients: number;
  activeEmployees: number;
}

const Analytics: React.FC = () => {
  const { user } = useAuth();
  const { tasks, employees, clients, loading, fetchTasks, fetchEmployees, fetchClients } = useDashboard();
  const [timeRange, setTimeRange] = useState('7days');
  const [selectedEmployee, setSelectedEmployee] = useState<string>('');
  const [analyticsData, setAnalyticsData] = useState<AnalyticsData[]>([]);

  useEffect(() => {
    fetchTasks();
    fetchEmployees();
    fetchClients();
    generateAnalyticsData();
  }, [timeRange]);

  const generateAnalyticsData = () => {
    const data: AnalyticsData[] = [];
    const now = new Date();
    const days = timeRange === '7days' ? 7 : timeRange === '30days' ? 30 : 90;

    for (let i = days - 1; i >= 0; i--) {
      const date = new Date(now.getTime() - (i * 24 * 60 * 60 * 1000));
      const dateStr = date.toISOString().split('T')[0];

      const dayTasks = tasks.filter(task => 
        task.createdAt.startsWith(dateStr) || 
        (task.completedTime && task.completedTime.startsWith(dateStr))
      );

      data.push({
        date: date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
        tasksCompleted: dayTasks.filter(t => t.status === 'completed').length,
        tasksPending: dayTasks.filter(t => t.status === 'pending').length,
        tasksMissed: dayTasks.filter(t => t.status === 'missed').length,
        newClients: clients.filter(c => c.admissionDate === dateStr).length,
        activeEmployees: employees.filter(e => e.status === 'Active').length,
      });
    }

    setAnalyticsData(data);
  };

  const getEmployeeStats = () => {
    const stats = employees.map(emp => {
      const empTasks = tasks.filter(t => t.assignedTo === emp.id);
      const completed = empTasks.filter(t => t.status === 'completed').length;
      const total = empTasks.length;
      const performance = total > 0 ? Math.round((completed / total) * 100) : 0;

      return {
        ...emp,
        taskCompletionRate: performance,
        totalTasks: total,
        completedTasks: completed,
        pendingTasks: empTasks.filter(t => t.status === 'pending').length,
        missedTasks: empTasks.filter(t => t.status === 'missed').length,
      };
    });

    return stats.sort((a, b) => b.taskCompletionRate - a.taskCompletionRate);
  };

  const getTaskTypeDistribution = () => {
    const typeCounts = tasks.reduce((acc, task) => {
      acc[task.type] = (acc[task.type] || 0) + 1;
      return acc;
    }, {} as Record<string, number>);

    return Object.entries(typeCounts).map(([type, count]) => ({
      name: type.charAt(0).toUpperCase() + type.slice(1),
      value: count,
    }));
  };

  const getTaskStatusDistribution = () => {
    const statusCounts = tasks.reduce((acc, task) => {
      acc[task.status] = (acc[task.status] || 0) + 1;
      return acc;
    }, {} as Record<string, number>);

    return Object.entries(statusCounts).map(([status, count]) => ({
      name: status.charAt(0).toUpperCase() + status.slice(1),
      value: count,
    }));
  };

  const COLORS = ['#0088FE', '#00C49F', '#FFBB28', '#FF8042', '#8884D8', '#82CA9D'];

  const employeeStats = getEmployeeStats();
  const taskTypeData = getTaskTypeDistribution();
  const taskStatusData = getTaskStatusDistribution();

  const summaryStats = {
    totalTasks: tasks.length,
    completedTasks: tasks.filter(t => t.status === 'completed').length,
    pendingTasks: tasks.filter(t => t.status === 'pending').length,
    missedTasks: tasks.filter(t => t.status === 'missed').length,
    totalEmployees: employees.length,
    activeEmployees: employees.filter(e => e.status === 'Active').length,
    totalClients: clients.length,
    activeClients: clients.filter(c => c.status === 'Active').length,
  };

  return (
    <Box>
      <Box display="flex" justifyContent="space-between" alignItems="center" mb={3}>
        <Typography variant="h4" component="h1">
          Business Intelligence
        </Typography>
        <Box display="flex" gap={2} alignItems="center">
          <FormControl size="small" sx={{ minWidth: 120 }}>
            <InputLabel>Time Range</InputLabel>
            <Select
              value={timeRange}
              label="Time Range"
              onChange={(e) => setTimeRange(e.target.value)}
            >
              <MenuItem value="7days">Last 7 Days</MenuItem>
              <MenuItem value="30days">Last 30 Days</MenuItem>
              <MenuItem value="90days">Last 90 Days</MenuItem>
            </Select>
          </FormControl>
          <Button
            variant="outlined"
            startIcon={<RefreshIcon />}
            onClick={generateAnalyticsData}
            disabled={loading}
          >
            Refresh
          </Button>
        </Box>
      </Box>

      {/* Summary Cards */}
      <Grid container spacing={3} mb={4}>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" justifyContent="space-between">
                <Box>
                  <Typography variant="h6" color="textSecondary">
                    Total Tasks
                  </Typography>
                  <Typography variant="h4" color="primary">
                    {summaryStats.totalTasks}
                  </Typography>
                </Box>
                <AssignmentIcon color="primary" sx={{ fontSize: 40 }} />
              </Box>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" justifyContent="space-between">
                <Box>
                  <Typography variant="h6" color="textSecondary">
                    Completion Rate
                  </Typography>
                  <Typography variant="h4" color="success.main">
                    {summaryStats.totalTasks > 0 ? Math.round((summaryStats.completedTasks / summaryStats.totalTasks) * 100) : 0}%
                  </Typography>
                </Box>
                <TrendingUpIcon color="success" sx={{ fontSize: 40 }} />
              </Box>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" justifyContent="space-between">
                <Box>
                  <Typography variant="h6" color="textSecondary">
                    Active Employees
                  </Typography>
                  <Typography variant="h4" color="info.main">
                    {summaryStats.activeEmployees}
                  </Typography>
                </Box>
                <PeopleIcon color="info" sx={{ fontSize: 40 }} />
              </Box>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" justifyContent="space-between">
                <Box>
                  <Typography variant="h6" color="textSecondary">
                    Active Clients
                  </Typography>
                  <Typography variant="h4" color="warning.main">
                    {summaryStats.activeClients}
                  </Typography>
                </Box>
                <PersonIcon color="warning" sx={{ fontSize: 40 }} />
              </Box>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      <Grid container spacing={3}>
        {/* Task Completion Trends */}
        <Grid item xs={12} lg={8}>
          <Card>
            <CardHeader title="Task Completion Trends" />
            <CardContent>
              <ResponsiveContainer width="100%" height={400}>
                <LineChart data={analyticsData}>
                  <CartesianGrid strokeDasharray="3 3" />
                  <XAxis dataKey="date" />
                  <YAxis />
                  <Tooltip />
                  <Legend />
                  <Line type="monotone" dataKey="tasksCompleted" stroke="#4caf50" strokeWidth={2} />
                  <Line type="monotone" dataKey="tasksPending" stroke="#ff9800" strokeWidth={2} />
                  <Line type="monotone" dataKey="tasksMissed" stroke="#f44336" strokeWidth={2} />
                </LineChart>
              </ResponsiveContainer>
            </CardContent>
          </Card>
        </Grid>

        {/* Task Type Distribution */}
        <Grid item xs={12} lg={4}>
          <Card>
            <CardHeader title="Task Type Distribution" />
            <CardContent>
              <ResponsiveContainer width="100%" height={400}>
                <PieChart>
                  <Pie
                    data={taskTypeData}
                    cx="50%"
                    cy="50%"
                    labelLine={false}
                    label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}
                    outerRadius={80}
                    fill="#8884d8"
                    dataKey="value"
                  >
                    {taskTypeData.map((entry, index) => (
                      <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                    ))}
                  </Pie>
                  <Tooltip />
                </PieChart>
              </ResponsiveContainer>
            </CardContent>
          </Card>
        </Grid>

        {/* Employee Performance */}
        <Grid item xs={12}>
          <Card>
            <CardHeader title="Employee Performance" />
            <CardContent>
              <Box height={400}>
                <ResponsiveContainer width="100%" height="100%">
                  <BarChart data={employeeStats.slice(0, 10)}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis dataKey="name" />
                    <YAxis />
                    <Tooltip />
                    <Legend />
                    <Bar dataKey="taskCompletionRate" fill="#4caf50" name="Completion Rate (%)" />
                    <Bar dataKey="completedTasks" fill="#2196f3" name="Completed Tasks" />
                    <Bar dataKey="pendingTasks" fill="#ff9800" name="Pending Tasks" />
                  </BarChart>
                </ResponsiveContainer>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Task Status Overview */}
        <Grid item xs={12} md={6}>
          <Card>
            <CardHeader title="Task Status Overview" />
            <CardContent>
              <ResponsiveContainer width="100%" height={300}>
                <PieChart>
                  <Pie
                    data={taskStatusData}
                    cx="50%"
                    cy="50%"
                    labelLine={false}
                    label={({ name, value }) => `${name}: ${value}`}
                    outerRadius={70}
                    fill="#8884d8"
                    dataKey="value"
                  >
                    {taskStatusData.map((entry, index) => (
                      <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                    ))}
                  </Pie>
                  <Tooltip />
                </PieChart>
              </ResponsiveContainer>
              <Box mt={2}>
                <Grid container spacing={2}>
                  <Grid item xs={6}>
                    <Chip label={`Completed: ${summaryStats.completedTasks}`} color="success" variant="outlined" />
                  </Grid>
                  <Grid item xs={6}>
                    <Chip label={`Pending: ${summaryStats.pendingTasks}`} color="warning" variant="outlined" />
                  </Grid>
                  <Grid item xs={6}>
                    <Chip label={`Missed: ${summaryStats.missedTasks}`} color="error" variant="outlined" />
                  </Grid>
                  <Grid item xs={6}>
                    <Chip label={`In Progress: ${tasks.filter(t => t.status === 'in_progress').length}`} color="info" variant="outlined" />
                  </Grid>
                </Grid>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Top Performers */}
        <Grid item xs={12} md={6}>
          <Card>
            <CardHeader title="Top Performers" />
            <CardContent>
              <Box>
                {employeeStats.slice(0, 5).map((emp, index) => (
                  <Box key={emp.id} display="flex" alignItems="center" justifyContent="space-between" mb={2} p={2} border={1} borderColor="grey.300" borderRadius={1}>
                    <Box>
                      <Typography variant="subtitle1" fontWeight="bold">
                        {emp.name}
                      </Typography>
                      <Typography variant="body2" color="textSecondary">
                        {emp.role} • {emp.email}
                      </Typography>
                    </Box>
                    <Box textAlign="right">
                      <Typography variant="h6" color="success.main">
                        {emp.taskCompletionRate}%
                      </Typography>
                      <Typography variant="body2" color="textSecondary">
                        {emp.completedTasks}/{emp.totalTasks} tasks
                      </Typography>
                    </Box>
                  </Box>
                ))}
              </Box>
            </CardContent>
          </Card>
        </Grid>
      </Grid>
    </Box>
  );
};

export default Analytics;