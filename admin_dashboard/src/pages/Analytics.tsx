import {
  Box,
  Paper,
  Grid,
  Card,
  CardContent,
  Typography,
} from '@mui/material';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from 'recharts';

// Analytics Dashboard Component
export default function Analytics() {
  // Sample data for charts
  const taskData = [
    { month: 'Jan', completed: 65, pending: 28 },
    { month: 'Feb', completed: 59, pending: 35 },
    { month: 'Mar', completed: 80, pending: 20 },
    { month: 'Apr', completed: 81, pending: 25 },
    { month: 'May', completed: 56, pending: 40 },
    { month: 'Jun', completed: 55, pending: 45 },
  ];

  const stats = [
    { label: 'Total Tasks', value: '284' },
    { label: 'Completed', value: '192' },
    { label: 'Pending', value: '76' },
    { label: 'Completion Rate', value: '67.6%' },
  ];

  return (
    <Box sx={{ flexGrow: 1 }}>
      <Typography variant="h4" sx={{ mb: 3, fontWeight: 'bold' }}>
        Analytics Dashboard
      </Typography>

      {/* Stats Cards */}
      <Grid container spacing={2} sx={{ mb: 3 }}>
        {stats.map((stat, index) => (
          <Grid item xs={12} sm={6} md={3} key={index}>
            <Card>
              <CardContent>
                <Typography color="textSecondary" gutterBottom>
                  {stat.label}
                </Typography>
                <Typography variant="h5">{stat.value}</Typography>
              </CardContent>
            </Card>
          </Grid>
        ))}
      </Grid>

      {/* Chart */}
      <Paper sx={{ p: 2 }}>
        <Typography variant="h6" sx={{ mb: 2 }}>
          Tasks Progress
        </Typography>
        <ResponsiveContainer width="100%" height={300}>
          <LineChart data={taskData}>
            <CartesianGrid strokeDasharray="3 3" />
            <XAxis dataKey="month" />
            <YAxis />
            <Tooltip />
            <Legend />
            <Line type="monotone" dataKey="completed" stroke="#8884d8" />
            <Line type="monotone" dataKey="pending" stroke="#82ca9d" />
          </LineChart>
        </ResponsiveContainer>
      </Paper>
    </Box>
  );
}
