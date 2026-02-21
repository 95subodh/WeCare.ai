import React, { useState, useEffect } from 'react';
import {
  Box,
  Typography,
  TextField,
  Button,
  Grid,
  Card,
  CardContent,
  Chip,
  IconButton,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Alert,
  Snackbar,
  Select,
  MenuItem,
  FormControl,
  InputLabel,
  Autocomplete,
} from '@mui/material';
import {
  Add as AddIcon,
  Edit as EditIcon,
  Delete as DeleteIcon,
  Search as SearchIcon,
  Refresh as RefreshIcon,
  Task as TaskIcon,
  CalendarToday as CalendarIcon,
} from '@mui/icons-material';
import { DataGrid, GridColDef, GridToolbar } from '@mui/x-data-grid';
import { useAuth } from '../contexts/AuthContext';
import { useDashboard } from '../contexts/DashboardContext';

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

const TaskManagement: React.FC = () => {
  const { user } = useAuth();
  const { tasks, employees, clients, loading, fetchTasks, addTask, updateTask, deleteTask } = useDashboard();
  const [searchTerm, setSearchTerm] = useState('');
  const [openAddDialog, setOpenAddDialog] = useState(false);
  const [openEditDialog, setOpenEditDialog] = useState(false);
  const [selectedTask, setSelectedTask] = useState<Task | null>(null);
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' });

  const [newTask, setNewTask] = useState({
    title: '',
    description: '',
    type: 'general' as const,
    priority: 'medium' as const,
    assignedTo: '',
    clientId: '',
    scheduledTime: new Date().toISOString().slice(0, 16),
  });

  useEffect(() => {
    fetchTasks();
  }, []);

  const handleAddTask = async () => {
    try {
      await addTask(newTask);
      setSnackbar({ open: true, message: 'Task created successfully', severity: 'success' });
      setOpenAddDialog(false);
      setNewTask({
        title: '',
        description: '',
        type: 'general',
        priority: 'medium',
        assignedTo: '',
        clientId: '',
        scheduledTime: new Date().toISOString().slice(0, 16),
      });
      fetchTasks();
    } catch (error) {
      setSnackbar({ open: true, message: 'Error creating task', severity: 'error' });
    }
  };

  const handleEditTask = async () => {
    if (!selectedTask) return;
    try {
      await updateTask(selectedTask.id, selectedTask);
      setSnackbar({ open: true, message: 'Task updated successfully', severity: 'success' });
      setOpenEditDialog(false);
      setSelectedTask(null);
      fetchTasks();
    } catch (error) {
      setSnackbar({ open: true, message: 'Error updating task', severity: 'error' });
    }
  };

  const handleDeleteTask = async (taskId: string) => {
    if (!window.confirm('Are you sure you want to delete this task?')) return;
    try {
      await deleteTask(taskId);
      setSnackbar({ open: true, message: 'Task deleted successfully', severity: 'success' });
      fetchTasks();
    } catch (error) {
      setSnackbar({ open: true, message: 'Error deleting task', severity: 'error' });
    }
  };

  const filteredTasks = tasks.filter(task =>
    task.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
    task.description.toLowerCase().includes(searchTerm.toLowerCase()) ||
    task.assignedTo.toLowerCase().includes(searchTerm.toLowerCase()) ||
    task.type.toLowerCase().includes(searchTerm.toLowerCase())
  );

  const getTypeColor = (type: string) => {
    switch (type) {
      case 'medication': return 'primary';
      case 'meal': return 'success';
      case 'hygiene': return 'info';
      case 'exercise': return 'warning';
      case 'companionship': return 'secondary';
      case 'medical_appointment': return 'error';
      default: return 'default';
    }
  };

  const getPriorityColor = (priority: string) => {
    switch (priority) {
      case 'high': return 'error';
      case 'medium': return 'warning';
      case 'low': return 'success';
      default: return 'default';
    }
  };

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'completed': return 'success';
      case 'in_progress': return 'warning';
      case 'pending': return 'default';
      case 'missed': return 'error';
      default: return 'default';
    }
  };

  const columns: GridColDef[] = [
    { field: 'title', headerName: 'Title', flex: 1, minWidth: 200 },
    { field: 'description', headerName: 'Description', flex: 1, minWidth: 250 },
    {
      field: 'type',
      headerName: 'Type',
      flex: 0.5,
      minWidth: 100,
      renderCell: (params) => (
        <Chip
          label={params.value}
          color={getTypeColor(params.value)}
          size="small"
          variant="outlined"
        />
      ),
    },
    {
      field: 'priority',
      headerName: 'Priority',
      flex: 0.5,
      minWidth: 80,
      renderCell: (params) => (
        <Chip
          label={params.value}
          color={getPriorityColor(params.value)}
          size="small"
        />
      ),
    },
    {
      field: 'status',
      headerName: 'Status',
      flex: 0.5,
      minWidth: 100,
      renderCell: (params) => (
        <Chip
          label={params.value}
          color={getStatusColor(params.value)}
          size="small"
        />
      ),
    },
    { field: 'assignedTo', headerName: 'Assigned To', flex: 1, minWidth: 150 },
    { field: 'clientId', headerName: 'Client', flex: 1, minWidth: 150 },
    {
      field: 'scheduledTime',
      headerName: 'Scheduled Time',
      flex: 0.5,
      minWidth: 150,
      renderCell: (params) => (
        <Box display="flex" alignItems="center" gap={1}>
          <CalendarIcon fontSize="small" />
          {new Date(params.value).toLocaleString()}
        </Box>
      ),
    },
    {
      field: 'actions',
      headerName: 'Actions',
      flex: 0.5,
      minWidth: 150,
      sortable: false,
      renderCell: (params) => (
        <Box>
          <IconButton
            size="small"
            onClick={() => {
              setSelectedTask(params.row as Task);
              setOpenEditDialog(true);
            }}
          >
            <EditIcon />
          </IconButton>
          <IconButton
            size="small"
            color="error"
            onClick={() => handleDeleteTask(params.row.id)}
          >
            <DeleteIcon />
          </IconButton>
        </Box>
      ),
    },
  ];

  return (
    <Box>
      <Box display="flex" justifyContent="space-between" alignItems="center" mb={3}>
        <Typography variant="h4" component="h1">
          Task Management
        </Typography>
        <Box display="flex" gap={2}>
          <Button
            variant="outlined"
            startIcon={<RefreshIcon />}
            onClick={() => fetchTasks()}
            disabled={loading}
          >
            Refresh
          </Button>
          <Button
            variant="contained"
            startIcon={<AddIcon />}
            onClick={() => setOpenAddDialog(true)}
          >
            Create Task
          </Button>
        </Box>
      </Box>

      <Grid container spacing={3}>
        <Grid item xs={12} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" gap={2} mb={2}>
                <TaskIcon color="primary" />
                <Typography variant="h6" gutterBottom>
                  Summary
                </Typography>
              </Box>
              <Box display="flex" flexDirection="column" gap={2}>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Total Tasks
                  </Typography>
                  <Typography variant="body2" fontWeight="bold">
                    {tasks.length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Completed
                  </Typography>
                  <Typography variant="body2" fontWeight="bold" color="success.main">
                    {tasks.filter(t => t.status === 'completed').length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    In Progress
                  </Typography>
                  <Typography variant="body2" fontWeight="bold" color="warning.main">
                    {tasks.filter(t => t.status === 'in_progress').length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Pending
                  </Typography>
                  <Typography variant="body2" fontWeight="bold">
                    {tasks.filter(t => t.status === 'pending').length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Missed
                  </Typography>
                  <Typography variant="body2" fontWeight="bold" color="error.main">
                    {tasks.filter(t => t.status === 'missed').length}
                  </Typography>
                </Box>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        <Grid item xs={12} md={9}>
          <Card>
            <CardContent>
              <Box display="flex" gap={2} mb={2}>
                <TextField
                  fullWidth
                  placeholder="Search tasks..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  InputProps={{
                    startAdornment: <SearchIcon color="action" />,
                  }}
                />
              </Box>

              <Box height={600}>
                <DataGrid
                  rows={filteredTasks}
                  columns={columns}
                  loading={loading}
                  pageSizeOptions={[10, 25, 50]}
                  initialState={{
                    pagination: {
                      paginationModel: { pageSize: 10 },
                    },
                  }}
                  slots={{
                    toolbar: GridToolbar,
                  }}
                  slotProps={{
                    toolbar: {
                      showQuickFilter: true,
                    },
                  }}
                />
              </Box>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Add Task Dialog */}
      <Dialog open={openAddDialog} onClose={() => setOpenAddDialog(false)} maxWidth="md" fullWidth>
        <DialogTitle>Create New Task</DialogTitle>
        <DialogContent>
          <Grid container spacing={2} mt={1}>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Task Title"
                value={newTask.title}
                onChange={(e) => setNewTask({ ...newTask, title: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth>
                <InputLabel>Task Type</InputLabel>
                <Select
                  value={newTask.type}
                  label="Task Type"
                  onChange={(e) => setNewTask({ ...newTask, type: e.target.value as Task['type'] })}
                >
                  <MenuItem value="medication">Medication</MenuItem>
                  <MenuItem value="meal">Meal</MenuItem>
                  <MenuItem value="hygiene">Hygiene</MenuItem>
                  <MenuItem value="exercise">Exercise</MenuItem>
                  <MenuItem value="companionship">Companionship</MenuItem>
                  <MenuItem value="medical_appointment">Medical Appointment</MenuItem>
                  <MenuItem value="shopping">Shopping</MenuItem>
                  <MenuItem value="general">General</MenuItem>
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12}>
              <TextField
                fullWidth
                label="Description"
                multiline
                rows={3}
                value={newTask.description}
                onChange={(e) => setNewTask({ ...newTask, description: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth>
                <InputLabel>Priority</InputLabel>
                <Select
                  value={newTask.priority}
                  label="Priority"
                  onChange={(e) => setNewTask({ ...newTask, priority: e.target.value as Task['priority'] })}
                >
                  <MenuItem value="high">High</MenuItem>
                  <MenuItem value="medium">Medium</MenuItem>
                  <MenuItem value="low">Low</MenuItem>
                  <MenuItem value="general">General</MenuItem>
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Scheduled Time"
                type="datetime-local"
                value={newTask.scheduledTime}
                onChange={(e) => setNewTask({ ...newTask, scheduledTime: e.target.value })}
                InputLabelProps={{
                  shrink: true,
                }}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <Autocomplete
                options={employees}
                getOptionLabel={(option) => option.name}
                renderInput={(params) => <TextField {...params} label="Assign To" />}
                value={employees.find(e => e.id === newTask.assignedTo) || null}
                onChange={(e, newValue) => setNewTask({ ...newTask, assignedTo: newValue?.id || '' })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <Autocomplete
                options={clients}
                getOptionLabel={(option) => option.name}
                renderInput={(params) => <TextField {...params} label="Client" />}
                value={clients.find(c => c.id === newTask.clientId) || null}
                onChange={(e, newValue) => setNewTask({ ...newTask, clientId: newValue?.id || '' })}
              />
            </Grid>
          </Grid>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenAddDialog(false)}>Cancel</Button>
          <Button variant="contained" onClick={handleAddTask} disabled={!newTask.title || !newTask.assignedTo || !newTask.clientId}>
            Create Task
          </Button>
        </DialogActions>
      </Dialog>

      {/* Edit Task Dialog */}
      <Dialog open={openEditDialog} onClose={() => setOpenEditDialog(false)} maxWidth="md" fullWidth>
        <DialogTitle>Edit Task</DialogTitle>
        <DialogContent>
          {selectedTask && (
            <Grid container spacing={2} mt={1}>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Task Title"
                  value={selectedTask.title}
                  onChange={(e) => setSelectedTask({ ...selectedTask, title: e.target.value })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <FormControl fullWidth>
                  <InputLabel>Task Type</InputLabel>
                  <Select
                    value={selectedTask.type}
                    label="Task Type"
                    onChange={(e) => setSelectedTask({ ...selectedTask, type: e.target.value as Task['type'] })}
                  >
                    <MenuItem value="medication">Medication</MenuItem>
                    <MenuItem value="meal">Meal</MenuItem>
                    <MenuItem value="hygiene">Hygiene</MenuItem>
                    <MenuItem value="exercise">Exercise</MenuItem>
                    <MenuItem value="companionship">Companionship</MenuItem>
                    <MenuItem value="medical_appointment">Medical Appointment</MenuItem>
                    <MenuItem value="shopping">Shopping</MenuItem>
                    <MenuItem value="general">General</MenuItem>
                  </Select>
                </FormControl>
              </Grid>
              <Grid item xs={12}>
                <TextField
                  fullWidth
                  label="Description"
                  multiline
                  rows={3}
                  value={selectedTask.description}
                  onChange={(e) => setSelectedTask({ ...selectedTask, description: e.target.value })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <FormControl fullWidth>
                  <InputLabel>Priority</InputLabel>
                  <Select
                    value={selectedTask.priority}
                    label="Priority"
                    onChange={(e) => setSelectedTask({ ...selectedTask, priority: e.target.value as Task['priority'] })}
                  >
                    <MenuItem value="high">High</MenuItem>
                    <MenuItem value="medium">Medium</MenuItem>
                    <MenuItem value="low">Low</MenuItem>
                    <MenuItem value="general">General</MenuItem>
                  </Select>
                </FormControl>
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Scheduled Time"
                  type="datetime-local"
                  value={selectedTask.scheduledTime}
                  onChange={(e) => setSelectedTask({ ...selectedTask, scheduledTime: e.target.value })}
                  InputLabelProps={{
                    shrink: true,
                  }}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <Autocomplete
                  options={employees}
                  getOptionLabel={(option) => option.name}
                  renderInput={(params) => <TextField {...params} label="Assign To" />}
                  value={employees.find(e => e.id === selectedTask.assignedTo) || null}
                  onChange={(e, newValue) => setSelectedTask({ ...selectedTask, assignedTo: newValue?.id || '' })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <Autocomplete
                  options={clients}
                  getOptionLabel={(option) => option.name}
                  renderInput={(params) => <TextField {...params} label="Client" />}
                  value={clients.find(c => c.id === selectedTask.clientId) || null}
                  onChange={(e, newValue) => setSelectedTask({ ...selectedTask, clientId: newValue?.id || '' })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <FormControl fullWidth>
                  <InputLabel>Status</InputLabel>
                  <Select
                    value={selectedTask.status}
                    label="Status"
                    onChange={(e) => setSelectedTask({ ...selectedTask, status: e.target.value as Task['status'] })}
                  >
                    <MenuItem value="pending">Pending</MenuItem>
                    <MenuItem value="in_progress">In Progress</MenuItem>
                    <MenuItem value="completed">Completed</MenuItem>
                    <MenuItem value="missed">Missed</MenuItem>
                  </Select>
                </FormControl>
              </Grid>
            </Grid>
          )}
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenEditDialog(false)}>Cancel</Button>
          <Button variant="contained" onClick={handleEditTask}>
            Update Task
          </Button>
        </DialogActions>
      </Dialog>

      {/* Snackbar for notifications */}
      <Snackbar
        open={snackbar.open}
        autoHideDuration={6000}
        onClose={() => setSnackbar({ ...snackbar, open: false })}
      >
        <Alert
          onClose={() => setSnackbar({ ...snackbar, open: false })}
          severity={snackbar.severity as 'success' | 'error'}
          sx={{ width: '100%' }}
        >
          {snackbar.message}
        </Alert>
      </Snackbar>
    </Box>
  );
};

export default TaskManagement;