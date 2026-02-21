import React, { useState, useEffect } from 'react';
import {
  Box,
  Card,
  CardContent,
  CardHeader,
  Grid,
  Typography,
  Chip,
  LinearProgress,
  Alert,
  Button,
  Select,
  MenuItem,
  FormControl,
  InputLabel,
  TextField,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Paper,
  IconButton,
  Tooltip,
} from '@mui/material';
import {
  BarChart,
  Bar,
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip as RechartsTooltip,
  Legend,
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell,
} from 'recharts';
import {
  TrendingUp,
  TrendingDown,
  Warning,
  CheckCircle,
  Error,
  Insights,
  Photo,
  Security,
} from '@mui/icons-material';
import { useDashboard } from '../contexts/DashboardContext';
import { Task, Employee, Client } from '../types';

interface AIAnalyticsProps {
  timeRange?: 'week' | 'month' | 'quarter';
  selectedEmployee?: string;
  selectedClient?: string;
}

interface ComplianceData {
  date: string;
  complianceRate: number;
  qualityScore: number;
  photoCount: number;
}

interface TaskTypeData {
  name: string;
  complianceRate: number;
  count: number;
  color: string;
}

interface IssueData {
  issue: string;
  count: number;
  severity: 'low' | 'medium' | 'high';
}

const AIAnalytics: React.FC<AIAnalyticsProps> = ({
  timeRange = 'week',
  selectedEmployee,
  selectedClient,
}) => {
  const { employees, clients, tasks, photos } = useDashboard();
  const [analyticsData, setAnalyticsData] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [selectedTaskType, setSelectedTaskType] = useState<string>('all');
  const [openIssuesDialog, setOpenIssuesDialog] = useState(false);
  const [selectedIssueType, setSelectedIssueType] = useState<'compliance' | 'safety'>('compliance');

  useEffect(() => {
    fetchAnalyticsData();
  }, [timeRange, selectedEmployee, selectedClient, selectedTaskType]);

  const fetchAnalyticsData = async () => {
    setLoading(true);
    try {
      // Simulate API call to get AI analytics data
      const data = await simulateAIAnalyticsData();
      setAnalyticsData(data);
    } catch (error) {
      console.error('Failed to fetch AI analytics:', error);
    } finally {
      setLoading(false);
    }
  };

  const simulateAIAnalyticsData = async (): Promise<any> => {
    // Simulate processing time
    await new Promise(resolve => setTimeout(resolve, 1000));

    // Generate sample data based on existing tasks and photos
    const complianceData: ComplianceData[] = [];
    const taskTypeData: TaskTypeData[] = [];
    const complianceIssues: IssueData[] = [];
    const safetyIssues: IssueData[] = [];

    // Generate time series data
    for (let i = 6; i >= 0; i--) {
      const date = new Date();
      date.setDate(date.getDate() - i);
      const dateString = date.toLocaleDateString();

      complianceData.push({
        date: dateString,
        complianceRate: Math.floor(Math.random() * 30) + 70, // 70-100%
        qualityScore: Math.floor(Math.random() * 20) + 75, // 75-95%
        photoCount: Math.floor(Math.random() * 10) + 5,
      });
    }

    // Generate task type data
    const taskTypes = ['medication', 'hygiene', 'meal', 'exercise', 'vitals'];
    taskTypes.forEach((type, index) => {
      taskTypeData.push({
        name: type.charAt(0).toUpperCase() + type.slice(1),
        complianceRate: Math.floor(Math.random() * 25) + 75,
        count: Math.floor(Math.random() * 20) + 10,
        color: getTaskTypeColor(index),
      });
    });

    // Generate issues data
    const complianceIssueTypes = [
      'No photo documentation',
      'Poor image quality',
      'Missing PPE',
      'Incorrect timing',
      'Incomplete task',
    ];

    const safetyIssueTypes = [
      'Slippery floor detected',
      'No safety equipment',
      'Client not secured',
      'Medication error risk',
      'Poor lighting conditions',
    ];

    complianceIssueTypes.forEach((issue, index) => {
      complianceIssues.push({
        issue,
        count: Math.floor(Math.random() * 5) + 1,
        severity: index < 2 ? 'high' : index < 4 ? 'medium' : 'low',
      });
    });

    safetyIssueTypes.forEach((issue, index) => {
      safetyIssues.push({
        issue,
        count: Math.floor(Math.random() * 3) + 1,
        severity: index < 2 ? 'high' : index < 4 ? 'medium' : 'low',
      });
    });

    return {
      complianceData,
      taskTypeData,
      complianceIssues,
      safetyIssues,
      summary: {
        totalPhotos: photos.length,
        averageCompliance: 85.2,
        averageQuality: 88.7,
        complianceTrend: '+12.5%',
        qualityTrend: '+8.3%',
        topIssues: complianceIssues.slice(0, 3),
        riskLevel: 'Low',
      },
    };
  };

  const getTaskTypeColor = (index: number): string => {
    const colors = ['#2196f3', '#4caf50', '#ff9800', '#9c27b0', '#f44336'];
    return colors[index % colors.length];
  };

  const getSeverityColor = (severity: string): string => {
    switch (severity) {
      case 'high': return '#f44336';
      case 'medium': return '#ff9800';
      case 'low': return '#4caf50';
      default: return '#757575';
    }
  };

  const getRiskLevelColor = (riskLevel: string): string => {
    switch (riskLevel) {
      case 'Low': return '#4caf50';
      case 'Medium': return '#ff9800';
      case 'High': return '#f44336';
      default: return '#757575';
    }
  };

  const formatPercentage = (value: number): string => {
    return `${value.toFixed(1)}%`;
  };

  const formatTrend = (trend: string): JSX.Element => {
    const isPositive = trend.startsWith('+');
    return (
      <Box display="flex" alignItems="center" gap={0.5}>
        {isPositive ? <TrendingUp fontSize="small" /> : <TrendingDown fontSize="small" />}
        <Typography variant="body2" color={isPositive ? 'success.main' : 'error.main'}>
          {trend}
        </Typography>
      </Box>
    );
  };

  if (loading) {
    return (
      <Box display="flex" justifyContent="center" alignItems="center" minHeight="400px">
        <Typography>Loading AI Analytics...</Typography>
      </Box>
    );
  }

  if (!analyticsData) {
    return (
      <Alert severity="error">
        Failed to load AI analytics data. Please try again later.
      </Alert>
    );
  }

  return (
    <Box>
      {/* Summary Cards */}
      <Grid container spacing={3} sx={{ mb: 3 }}>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" justifyContent="space-between">
                <Box>
                  <Typography color="textSecondary" gutterBottom variant="body2">
                    Total Photos Analyzed
                  </Typography>
                  <Typography variant="h4">
                    {analyticsData.summary.totalPhotos}
                  </Typography>
                </Box>
                <Photo fontSize="large" color="primary" />
              </Box>
              <Box mt={1}>
                {formatTrend('+15.2%')}
              </Box>
            </CardContent>
          </Card>
        </Grid>

        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" justifyContent="space-between">
                <Box>
                  <Typography color="textSecondary" gutterBottom variant="body2">
                    Average Compliance
                  </Typography>
                  <Typography variant="h4" color="success.main">
                    {formatPercentage(analyticsData.summary.averageCompliance)}
                  </Typography>
                </Box>
                <CheckCircle fontSize="large" color="success" />
              </Box>
              <Box mt={1}>
                {formatTrend(analyticsData.summary.complianceTrend)}
              </Box>
            </CardContent>
          </Card>
        </Grid>

        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" justifyContent="space-between">
                <Box>
                  <Typography color="textSecondary" gutterBottom variant="body2">
                    Average Quality Score
                  </Typography>
                  <Typography variant="h4" color="primary">
                    {formatPercentage(analyticsData.summary.averageQuality)}
                  </Typography>
                </Box>
                <Insights fontSize="large" color="primary" />
              </Box>
              <Box mt={1}>
                {formatTrend(analyticsData.summary.qualityTrend)}
              </Box>
            </CardContent>
          </Card>
        </Grid>

        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" justifyContent="space-between">
                <Box>
                  <Typography color="textSecondary" gutterBottom variant="body2">
                    Risk Level
                  </Typography>
                  <Typography variant="h4" color={getRiskLevelColor(analyticsData.summary.riskLevel)}>
                    {analyticsData.summary.riskLevel}
                  </Typography>
                </Box>
                <Security fontSize="large" sx={{ color: getRiskLevelColor(analyticsData.summary.riskLevel) }} />
              </Box>
              <Box mt={1}>
                <Typography variant="body2" color="textSecondary">
                  Overall system compliance
                </Typography>
              </Box>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Charts Grid */}
      <Grid container spacing={3}>
        {/* Compliance Trend Chart */}
        <Grid item xs={12} md={6}>
          <Card>
            <CardHeader title="Compliance & Quality Trend" />
            <CardContent>
              <ResponsiveContainer width="100%" height={300}>
                <LineChart data={analyticsData.complianceData}>
                  <CartesianGrid strokeDasharray="3 3" />
                  <XAxis dataKey="date" />
                  <YAxis />
                  <RechartsTooltip />
                  <Legend />
                  <Line type="monotone" dataKey="complianceRate" stroke="#2196f3" strokeWidth={2} />
                  <Line type="monotone" dataKey="qualityScore" stroke="#4caf50" strokeWidth={2} />
                </LineChart>
              </ResponsiveContainer>
            </CardContent>
          </Card>
        </Grid>

        {/* Task Type Compliance */}
        <Grid item xs={12} md={6}>
          <Card>
            <CardHeader title="Task Type Compliance" />
            <CardContent>
              <ResponsiveContainer width="100%" height={300}>
                <PieChart>
                  <Pie
                    data={analyticsData.taskTypeData}
                    cx="50%"
                    cy="50%"
                    labelLine={false}
                    label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}
                    outerRadius={80}
                    fill="#8884d8"
                    dataKey="complianceRate"
                  >
                    {analyticsData.taskTypeData.map((entry: TaskTypeData, index: number) => (
                      <Cell key={`cell-${index}`} fill={entry.color} />
                    ))}
                  </Pie>
                  <RechartsTooltip />
                </PieChart>
              </ResponsiveContainer>
              <Box mt={2}>
                <Grid container spacing={1}>
                  {analyticsData.taskTypeData.map((task: TaskTypeData, index: number) => (
                    <Grid item key={index}>
                      <Chip
                        label={`${task.name}: ${task.complianceRate.toFixed(0)}%`}
                        style={{ backgroundColor: task.color, color: 'white' }}
                      />
                    </Grid>
                  ))}
                </Grid>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Photo Count vs Compliance */}
        <Grid item xs={12} md={6}>
          <Card>
            <CardHeader title="Photo Count vs Compliance" />
            <CardContent>
              <ResponsiveContainer width="100%" height={300}>
                <BarChart data={analyticsData.complianceData}>
                  <CartesianGrid strokeDasharray="3 3" />
                  <XAxis dataKey="date" />
                  <YAxis yAxisId="left" orientation="left" />
                  <YAxis yAxisId="right" orientation="right" />
                  <RechartsTooltip />
                  <Legend />
                  <Bar yAxisId="left" dataKey="photoCount" fill="#2196f3" name="Photos" />
                  <Bar yAxisId="right" dataKey="complianceRate" fill="#4caf50" name="Compliance %" />
                </BarChart>
              </ResponsiveContainer>
            </CardContent>
          </Card>
        </Grid>

        {/* Top Issues */}
        <Grid item xs={12} md={6}>
          <Card>
            <CardHeader 
              title="Top Compliance Issues" 
              action={
                <Button 
                  variant="outlined" 
                  onClick={() => {
                    setSelectedIssueType('compliance');
                    setOpenIssuesDialog(true);
                  }}
                >
                  View All Issues
                </Button>
              }
            />
            <CardContent>
              {analyticsData.summary.topIssues.map((issue: IssueData, index: number) => (
                <Box key={index} display="flex" alignItems="center" justifyContent="space-between" mb={1}>
                  <Box display="flex" alignItems="center" gap={1}>
                    <Warning color={issue.severity === 'high' ? 'error' : issue.severity === 'medium' ? 'warning' : 'success'} />
                    <Typography>{issue.issue}</Typography>
                  </Box>
                  <Chip 
                    label={`${issue.count} occurrences`} 
                    color={issue.severity === 'high' ? 'error' : issue.severity === 'medium' ? 'warning' : 'success'}
                  />
                </Box>
              ))}
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Issues Dialog */}
      <Dialog open={openIssuesDialog} onClose={() => setOpenIssuesDialog(false)} maxWidth="md" fullWidth>
        <DialogTitle>
          {selectedIssueType === 'compliance' ? 'Compliance Issues' : 'Safety Issues'}
        </DialogTitle>
        <DialogContent>
          <TableContainer>
            <Table>
              <TableHead>
                <TableRow>
                  <TableCell>Issue</TableCell>
                  <TableCell>Count</TableCell>
                  <TableCell>Severity</TableCell>
                  <TableCell>Actions</TableCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {(selectedIssueType === 'compliance' ? analyticsData.complianceIssues : analyticsData.safetyIssues).map((issue: IssueData, index: number) => (
                  <TableRow key={index}>
                    <TableCell>{issue.issue}</TableCell>
                    <TableCell>{issue.count}</TableCell>
                    <TableCell>
                      <Chip 
                        label={issue.severity} 
                        color={issue.severity === 'high' ? 'error' : issue.severity === 'medium' ? 'warning' : 'success'}
                      />
                    </TableCell>
                    <TableCell>
                      <Tooltip title="Generate Report">
                        <IconButton>
                          <Error />
                        </IconButton>
                      </Tooltip>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </TableContainer>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenIssuesDialog(false)}>Close</Button>
          <Button variant="contained" color="primary">
            Export Report
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
};

export default AIAnalytics;