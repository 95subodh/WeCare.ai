import React, { useState, useEffect } from 'react';
import { Box, Grid, Typography, Card, CardContent, Chip, LinearProgress, Alert, Button, Tabs, Tab } from '@mui/material';
import { BarChart, Bar, LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer, PieChart, Pie, Cell } from 'recharts';
import { TrendingUp, TrendingDown, Warning, CheckCircle, Error, Insights, Photo, Security } from '@mui/icons-material';
import { useDashboard } from '../contexts/DashboardContext';
import AIAnalytics from '../components/AIAnalytics';

interface TabPanelProps {
  children?: React.ReactNode;
  index: number;
  value: number;
}

function TabPanel(props: TabPanelProps) {
  const { children, value, index, ...other } = props;

  return (
    <div
      role="tabpanel"
      hidden={value !== index}
      id={`simple-tabpanel-${index}`}
      aria-labelledby={`simple-tab-${index}`}
      {...other}
    >
      {value === index && (
        <Box sx={{ p: 3 }}>
          {children}
        </Box>
      )}
    </div>
  );
}

function a11yProps(index: number) {
  return {
    id: `simple-tab-${index}`,
    'aria-controls': `simple-tabpanel-${index}`,
  };
}

const AIEnhancedAnalytics: React.FC = () => {
  const [tabValue, setTabValue] = useState(0);
  const { employees, clients, tasks, photos } = useDashboard();

  const handleChange = (event: React.SyntheticEvent, newValue: number) => {
    setTabValue(newValue);
  };

  // Calculate AI metrics
  const calculateAIMetrics = () => {
    const totalPhotos = photos.length;
    const photosWithAI = photos.filter(p => p.aiAnalysis).length;
    const averageCompliance = photosWithAI > 0 
      ? photos.filter(p => p.aiAnalysis).reduce((sum, p) => sum + p.aiAnalysis!.overallCompliance, 0) / photosWithAI 
      : 0;
    const averageQuality = photosWithAI > 0 
      ? photos.filter(p => p.aiAnalysis).reduce((sum, p) => sum + p.aiAnalysis!.qualityScore, 0) / photosWithAI 
      : 0;

    return {
      totalPhotos,
      photosWithAI,
      averageCompliance,
      averageQuality,
      aiCoverage: totalPhotos > 0 ? (photosWithAI / totalPhotos) * 100 : 0,
    };
  };

  const aiMetrics = calculateAIMetrics();

  // Generate compliance data for charts
  const generateComplianceData = () => {
    const data = [];
    const days = 7;
    
    for (let i = days - 1; i >= 0; i--) {
      const date = new Date();
      date.setDate(date.getDate() - i);
      
      data.push({
        date: date.toLocaleDateString(),
        compliance: Math.floor(Math.random() * 20) + 75,
        quality: Math.floor(Math.random() * 15) + 80,
        photos: Math.floor(Math.random() * 10) + 5,
      });
    }
    
    return data;
  };

  const complianceData = generateComplianceData();

  // Generate task type data
  const taskTypeData = [
    { name: 'Medication', value: 85, color: '#2196f3' },
    { name: 'Hygiene', value: 78, color: '#4caf50' },
    { name: 'Meal', value: 92, color: '#ff9800' },
    { name: 'Exercise', value: 88, color: '#9c27b0' },
    { name: 'Vitals', value: 81, color: '#f44336' },
  ];

  return (
    <Box>
      <Box display="flex" justifyContent="space-between" alignItems="center" mb={3}>
        <Typography variant="h4" component="h1">
          AI-Powered Analytics
        </Typography>
        <Box>
          <Chip 
            icon={<Insights />} 
            label={`AI Coverage: ${aiMetrics.aiCoverage.toFixed(1)}%`} 
            color={aiMetrics.aiCoverage > 80 ? "success" : aiMetrics.aiCoverage > 50 ? "warning" : "error"}
          />
        </Box>
      </Box>

      {/* AI Metrics Summary */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" justifyContent="space-between">
                <Box>
                  <Typography color="textSecondary" gutterBottom variant="body2">
                    Photos Analyzed
                  </Typography>
                  <Typography variant="h4">
                    {aiMetrics.photosWithAI}
                  </Typography>
                </Box>
                <Photo fontSize="large" color="primary" />
              </Box>
              <Box mt={1}>
                <LinearProgress 
                  variant="determinate" 
                  value={aiMetrics.aiCoverage} 
                  color={aiMetrics.aiCoverage > 80 ? "success" : aiMetrics.aiCoverage > 50 ? "warning" : "error"}
                />
                <Typography variant="caption" color="textSecondary">
                  {aiMetrics.aiCoverage.toFixed(1)}% of total photos
                </Typography>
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
                    {aiMetrics.averageCompliance.toFixed(1)}%
                  </Typography>
                </Box>
                <CheckCircle fontSize="large" color="success" />
              </Box>
              <Box mt={1}>
                <LinearProgress 
                  variant="determinate" 
                  value={aiMetrics.averageCompliance} 
                  color="success"
                />
                <Typography variant="caption" color="textSecondary">
                  Overall compliance score
                </Typography>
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
                    Average Quality
                  </Typography>
                  <Typography variant="h4" color="primary">
                    {aiMetrics.averageQuality.toFixed(1)}%
                  </Typography>
                </Box>
                <Insights fontSize="large" color="primary" />
              </Box>
              <Box mt={1}>
                <LinearProgress 
                  variant="determinate" 
                  value={aiMetrics.averageQuality} 
                  color="primary"
                />
                <Typography variant="caption" color="textSecondary">
                  Photo quality score
                </Typography>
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
                  <Typography variant="h4" color="#4caf50">
                    Low
                  </Typography>
                </Box>
                <Security fontSize="large" sx={{ color: '#4caf50' }} />
              </Box>
              <Box mt={1}>
                <Typography variant="caption" color="textSecondary">
                  Based on AI analysis of compliance patterns
                </Typography>
              </Box>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Tabs for different analytics views */}
      <Card>
        <Box sx={{ borderBottom: 1, borderColor: 'divider' }}>
          <Tabs value={tabValue} onChange={handleChange} aria-label="AI analytics tabs">
            <Tab label="Overview" {...a11yProps(0)} />
            <Tab label="Compliance Trends" {...a11yProps(1)} />
            <Tab label="Task Analysis" {...a11yProps(2)} />
            <Tab label="Quality Insights" {...a11yProps(3)} />
          </Tabs>
        </Box>

        {/* Overview Tab */}
        <TabPanel value={tabValue} index={0}>
          <Grid container spacing={3}>
            <Grid item xs={12} md={8}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Compliance & Quality Trends
                  </Typography>
                  <ResponsiveContainer width="100%" height={300}>
                    <LineChart data={complianceData}>
                      <CartesianGrid strokeDasharray="3 3" />
                      <XAxis dataKey="date" />
                      <YAxis />
                      <Tooltip />
                      <Legend />
                      <Line type="monotone" dataKey="compliance" stroke="#2196f3" strokeWidth={2} dot={{ fill: '#2196f3' }} />
                      <Line type="monotone" dataKey="quality" stroke="#4caf50" strokeWidth={2} dot={{ fill: '#4caf50' }} />
                    </LineChart>
                  </ResponsiveContainer>
                </CardContent>
              </Card>
            </Grid>

            <Grid item xs={12} md={4}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Task Type Compliance
                  </Typography>
                  <ResponsiveContainer width="100%" height={300}>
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
                          <Cell key={`cell-${index}`} fill={entry.color} />
                        ))}
                      </Pie>
                      <Tooltip />
                    </PieChart>
                  </ResponsiveContainer>
                  <Box mt={2}>
                    <Grid container spacing={1}>
                      {taskTypeData.map((task, index) => (
                        <Grid item key={index}>
                          <Chip
                            label={`${task.name}: ${task.value}%`}
                            style={{ backgroundColor: task.color, color: 'white' }}
                          />
                        </Grid>
                      ))}
                    </Grid>
                  </Box>
                </CardContent>
              </Card>
            </Grid>

            <Grid item xs={12}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    AI Insights Summary
                  </Typography>
                  <Grid container spacing={2}>
                    <Grid item xs={12} sm={6} md={3}>
                      <Box display="flex" alignItems="center" gap={2}>
                        <Warning color="warning" />
                        <Box>
                          <Typography variant="h6">12</Typography>
                          <Typography variant="body2" color="textSecondary">Compliance Issues</Typography>
                        </Box>
                      </Box>
                    </Grid>
                    <Grid item xs={12} sm={6} md={3}>
                      <Box display="flex" alignItems="center" gap={2}>
                        <Error color="error" />
                        <Box>
                          <Typography variant="h6">3</Typography>
                          <Typography variant="body2" color="textSecondary">Safety Concerns</Typography>
                        </Box>
                      </Box>
                    </Grid>
                    <Grid item xs={12} sm={6} md={3}>
                      <Box display="flex" alignItems="center" gap={2}>
                        <CheckCircle color="success" />
                        <Box>
                          <Typography variant="h6">87%</Typography>
                          <Typography variant="body2" color="textSecondary">Tasks Compliant</Typography>
                        </Box>
                      </Box>
                    </Grid>
                    <Grid item xs={12} sm={6} md={3}>
                      <Box display="flex" alignItems="center" gap={2}>
                        <Photo color="primary" />
                        <Box>
                          <Typography variant="h6">245</Typography>
                          <Typography variant="body2" color="textSecondary">Photos Processed</Typography>
                        </Box>
                      </Box>
                    </Grid>
                  </Grid>
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        </TabPanel>

        {/* Compliance Trends Tab */}
        <TabPanel value={tabValue} index={1}>
          <Grid container spacing={3}>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Weekly Compliance Trend
                  </Typography>
                  <ResponsiveContainer width="100%" height={300}>
                    <BarChart data={complianceData}>
                      <CartesianGrid strokeDasharray="3 3" />
                      <XAxis dataKey="date" />
                      <YAxis />
                      <Tooltip />
                      <Legend />
                      <Bar dataKey="compliance" fill="#2196f3" name="Compliance %" />
                    </BarChart>
                  </ResponsiveContainer>
                </CardContent>
              </Card>
            </Grid>

            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Quality Score Distribution
                  </Typography>
                  <ResponsiveContainer width="100%" height={300}>
                    <BarChart data={complianceData}>
                      <CartesianGrid strokeDasharray="3 3" />
                      <XAxis dataKey="date" />
                      <YAxis />
                      <Tooltip />
                      <Legend />
                      <Bar dataKey="quality" fill="#4caf50" name="Quality Score" />
                    </BarChart>
                  </ResponsiveContainer>
                </CardContent>
              </Card>
            </Grid>

            <Grid item xs={12}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Compliance Issues by Category
                  </Typography>
                  <Grid container spacing={2}>
                    {[
                      { category: 'Photo Quality', count: 8, severity: 'medium' },
                      { category: 'Task Completion', count: 15, severity: 'high' },
                      { category: 'Documentation', count: 6, severity: 'low' },
                      { category: 'Timing', count: 12, severity: 'medium' },
                    ].map((issue, index) => (
                      <Grid item xs={12} sm={6} md={3} key={index}>
                        <Card variant="outlined">
                          <CardContent>
                            <Typography variant="subtitle2" color="textSecondary" gutterBottom>
                              {issue.category}
                            </Typography>
                            <Box display="flex" alignItems="center" justifyContent="space-between">
                              <Typography variant="h6">{issue.count}</Typography>
                              <Chip 
                                label={issue.severity} 
                                size="small"
                                color={issue.severity === 'high' ? 'error' : issue.severity === 'medium' ? 'warning' : 'success'}
                              />
                            </Box>
                          </CardContent>
                        </Card>
                      </Grid>
                    ))}
                  </Grid>
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        </TabPanel>

        {/* Task Analysis Tab */}
        <TabPanel value={tabValue} index={2}>
          <Grid container spacing={3}>
            <Grid item xs={12} md={8}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Task Type Performance
                  </Typography>
                  <ResponsiveContainer width="100%" height={400}>
                    <BarChart data={taskTypeData}>
                      <CartesianGrid strokeDasharray="3 3" />
                      <XAxis dataKey="name" />
                      <YAxis />
                      <Tooltip />
                      <Legend />
                      <Bar dataKey="value" fill={(entry) => entry.color} />
                    </BarChart>
                  </ResponsiveContainer>
                </CardContent>
              </Card>
            </Grid>

            <Grid item xs={12} md={4}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Top Performing Tasks
                  </Typography>
                  <Box>
                    {[
                      { name: 'Meal Preparation', score: 95, icon: '🍽️' },
                      { name: 'Exercise Assistance', score: 92, icon: '🏃' },
                      { name: 'Medication Administration', score: 88, icon: '💊' },
                      { name: 'Hygiene Care', score: 85, icon: '🚿' },
                      { name: 'Vitals Monitoring', score: 81, icon: '📊' },
                    ].map((task, index) => (
                      <Box key={index} display="flex" alignItems="center" justifyContent="space-between" mb={2}>
                        <Box display="flex" alignItems="center" gap={2}>
                          <Typography>{task.icon}</Typography>
                          <Typography>{task.name}</Typography>
                        </Box>
                        <Chip label={`${task.score}%`} color="success" />
                      </Box>
                    ))}
                  </Box>
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        </TabPanel>

        {/* Quality Insights Tab */}
        <TabPanel value={tabValue} index={3}>
          <Grid container spacing={3}>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Photo Quality Analysis
                  </Typography>
                  <ResponsiveContainer width="100%" height={300}>
                    <LineChart data={complianceData}>
                      <CartesianGrid strokeDasharray="3 3" />
                      <XAxis dataKey="date" />
                      <YAxis />
                      <Tooltip />
                      <Legend />
                      <Line type="monotone" dataKey="quality" stroke="#4caf50" strokeWidth={2} />
                    </LineChart>
                  </ResponsiveContainer>
                </CardContent>
              </Card>
            </Grid>

            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Quality Issues Breakdown
                  </Typography>
                  <Grid container spacing={2}>
                    {[
                      { issue: 'Blurry Images', count: 15, percentage: 25 },
                      { issue: 'Poor Lighting', count: 12, percentage: 20 },
                      { issue: 'Wrong Angle', count: 8, percentage: 13 },
                      { issue: 'No Client Visible', count: 6, percentage: 10 },
                      { issue: 'Incomplete Task', count: 19, percentage: 32 },
                    ].map((qualityIssue, index) => (
                      <Grid item xs={12} key={index}>
                        <Box display="flex" alignItems="center" justifyContent="space-between" mb={1}>
                          <Typography>{qualityIssue.issue}</Typography>
                          <Box display="flex" alignItems="center" gap={2}>
                            <Typography variant="body2" color="textSecondary">{qualityIssue.count}</Typography>
                            <LinearProgress 
                              variant="determinate" 
                              value={qualityIssue.percentage} 
                              sx={{ width: 100 }}
                            />
                          </Box>
                        </Box>
                      </Grid>
                    ))}
                  </Grid>
                </CardContent>
              </Card>
            </Grid>

            <Grid item xs={12}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    AI Recommendations
                  </Typography>
                  <Grid container spacing={2}>
                    <Grid item xs={12} sm={6} md={4}>
                      <Card variant="outlined">
                        <CardContent>
                          <Typography variant="subtitle2" color="textSecondary" gutterBottom>
                            📸 Photo Quality
                          </Typography>
                          <Typography variant="body2">
                            Ensure good lighting and steady camera for better image quality
                          </Typography>
                        </CardContent>
                      </Card>
                    </Grid>
                    <Grid item xs={12} sm={6} md={4}>
                      <Card variant="outlined">
                        <CardContent>
                          <Typography variant="subtitle2" color="textSecondary" gutterBottom>
                            ⏰ Timing
                          </Typography>
                          <Typography variant="body2">
                            Complete tasks within recommended time windows for better compliance
                          </Typography>
                        </CardContent>
                      </Card>
                    </Grid>
                    <Grid item xs={12} sm={6} md={4}>
                      <Card variant="outlined">
                        <CardContent>
                          <Typography variant="subtitle2" color="textSecondary" gutterBottom>
                            🛡️ Safety
                          </Typography>
                          <Typography variant="body2">
                            Always use appropriate PPE and follow safety protocols
                          </Typography>
                        </CardContent>
                      </Card>
                    </Grid>
                  </Grid>
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        </TabPanel>
      </Card>
    </Box>
  );
};

export default AIEnhancedAnalytics;