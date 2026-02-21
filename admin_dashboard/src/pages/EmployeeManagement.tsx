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
} from '@mui/material';
import {
  Add as AddIcon,
  Edit as EditIcon,
  Delete as DeleteIcon,
  Search as SearchIcon,
  Refresh as RefreshIcon,
} from '@mui/icons-material';
import { DataGrid, GridColDef, GridToolbar } from '@mui/x-data-grid';
import { useAuth } from '../contexts/AuthContext';
import { useDashboard } from '../contexts/DashboardContext';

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

const EmployeeManagement: React.FC = () => {
  const { user } = useAuth();
  const { employees, loading, fetchEmployees, addEmployee, updateEmployee, deleteEmployee } = useDashboard();
  const [searchTerm, setSearchTerm] = useState('');
  const [openAddDialog, setOpenAddDialog] = useState(false);
  const [openEditDialog, setOpenEditDialog] = useState(false);
  const [selectedEmployee, setSelectedEmployee] = useState<Employee | null>(null);
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' });

  const [newEmployee, setNewEmployee] = useState({
    name: '',
    email: '',
    role: 'Caregiver' as const,
    status: 'Active' as const,
  });

  useEffect(() => {
    fetchEmployees();
  }, []);

  const handleAddEmployee = async () => {
    try {
      await addEmployee(newEmployee);
      setSnackbar({ open: true, message: 'Employee added successfully', severity: 'success' });
      setOpenAddDialog(false);
      setNewEmployee({ name: '', email: '', role: 'Caregiver', status: 'Active' });
      fetchEmployees();
    } catch (error) {
      setSnackbar({ open: true, message: 'Error adding employee', severity: 'error' });
    }
  };

  const handleEditEmployee = async () => {
    if (!selectedEmployee) return;
    try {
      await updateEmployee(selectedEmployee.id, selectedEmployee);
      setSnackbar({ open: true, message: 'Employee updated successfully', severity: 'success' });
      setOpenEditDialog(false);
      setSelectedEmployee(null);
      fetchEmployees();
    } catch (error) {
      setSnackbar({ open: true, message: 'Error updating employee', severity: 'error' });
    }
  };

  const handleDeleteEmployee = async (employeeId: string) => {
    if (!window.confirm('Are you sure you want to delete this employee?')) return;
    try {
      await deleteEmployee(employeeId);
      setSnackbar({ open: true, message: 'Employee deleted successfully', severity: 'success' });
      fetchEmployees();
    } catch (error) {
      setSnackbar({ open: true, message: 'Error deleting employee', severity: 'error' });
    }
  };

  const filteredEmployees = employees.filter(employee =>
    employee.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
    employee.email.toLowerCase().includes(searchTerm.toLowerCase()) ||
    employee.role.toLowerCase().includes(searchTerm.toLowerCase())
  );

  const columns: GridColDef[] = [
    { field: 'name', headerName: 'Name', flex: 1, minWidth: 200 },
    { field: 'email', headerName: 'Email', flex: 1, minWidth: 250 },
    {
      field: 'role',
      headerName: 'Role',
      flex: 0.5,
      minWidth: 100,
      renderCell: (params) => (
        <Chip
          label={params.value}
          color={params.value === 'Manager' ? 'primary' : 'default'}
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
          color={params.value === 'Active' ? 'success' : params.value === 'Inactive' ? 'default' : 'error'}
          size="small"
        />
      ),
    },
    {
      field: 'tasksCompleted',
      headerName: 'Tasks Completed',
      flex: 0.5,
      minWidth: 120,
      renderCell: (params) => `${params.value}/${params.row.tasksTotal}`,
    },
    {
      field: 'performanceScore',
      headerName: 'Performance',
      flex: 0.5,
      minWidth: 100,
      renderCell: (params) => (
        <Box display="flex" alignItems="center">
          <Box width="100px" height="4px" bgcolor="grey.300" borderRadius="2px">
            <Box
              width={`${params.value}%`}
              height="100%"
              bgcolor={params.value > 80 ? 'success.main' : params.value > 60 ? 'warning.main' : 'error.main'}
              borderRadius="2px"
            />
          </Box>
          <Typography variant="body2" ml={1}>{params.value}%</Typography>
        </Box>
      ),
    },
    {
      field: 'lastLogin',
      headerName: 'Last Login',
      flex: 0.5,
      minWidth: 120,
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
              setSelectedEmployee(params.row as Employee);
              setOpenEditDialog(true);
            }}
          >
            <EditIcon />
          </IconButton>
          <IconButton
            size="small"
            color="error"
            onClick={() => handleDeleteEmployee(params.row.id)}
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
          Employee Management
        </Typography>
        <Box display="flex" gap={2}>
          <Button
            variant="outlined"
            startIcon={<RefreshIcon />}
            onClick={() => fetchEmployees()}
            disabled={loading}
          >
            Refresh
          </Button>
          <Button
            variant="contained"
            startIcon={<AddIcon />}
            onClick={() => setOpenAddDialog(true)}
          >
            Add Employee
          </Button>
        </Box>
      </Box>

      <Grid container spacing={3}>
        <Grid item xs={12} md={3}>
          <Card>
            <CardContent>
              <Typography variant="h6" gutterBottom>
                Summary
              </Typography>
              <Box display="flex" flexDirection="column" gap={2}>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Total Employees
                  </Typography>
                  <Typography variant="body2" fontWeight="bold">
                    {employees.length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Active Employees
                  </Typography>
                  <Typography variant="body2" fontWeight="bold" color="success.main">
                    {employees.filter(e => e.status === 'Active').length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Caregivers
                  </Typography>
                  <Typography variant="body2" fontWeight="bold">
                    {employees.filter(e => e.role === 'Caregiver').length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Managers
                  </Typography>
                  <Typography variant="body2" fontWeight="bold">
                    {employees.filter(e => e.role === 'Manager').length}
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
                  placeholder="Search employees..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  InputProps={{
                    startAdornment: <SearchIcon color="action" />,
                  }}
                />
              </Box>

              <Box height={600}>
                <DataGrid
                  rows={filteredEmployees}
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

      {/* Add Employee Dialog */}
      <Dialog open={openAddDialog} onClose={() => setOpenAddDialog(false)} maxWidth="sm" fullWidth>
        <DialogTitle>Add New Employee</DialogTitle>
        <DialogContent>
          <Grid container spacing={2} mt={1}>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Name"
                value={newEmployee.name}
                onChange={(e) => setNewEmployee({ ...newEmployee, name: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Email"
                type="email"
                value={newEmployee.email}
                onChange={(e) => setNewEmployee({ ...newEmployee, email: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                select
                label="Role"
                value={newEmployee.role}
                onChange={(e) => setNewEmployee({ ...newEmployee, role: e.target.value as 'Manager' | 'Caregiver' })}
                SelectProps={{
                  native: true,
                }}
              >
                <option value="Caregiver">Caregiver</option>
                <option value="Manager">Manager</option>
              </TextField>
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                select
                label="Status"
                value={newEmployee.status}
                onChange={(e) => setNewEmployee({ ...newEmployee, status: e.target.value as 'Active' | 'Inactive' | 'Suspended' })}
                SelectProps={{
                  native: true,
                }}
              >
                <option value="Active">Active</option>
                <option value="Inactive">Inactive</option>
                <option value="Suspended">Suspended</option>
              </TextField>
            </Grid>
          </Grid>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenAddDialog(false)}>Cancel</Button>
          <Button variant="contained" onClick={handleAddEmployee} disabled={!newEmployee.name || !newEmployee.email}>
            Add Employee
          </Button>
        </DialogActions>
      </Dialog>

      {/* Edit Employee Dialog */}
      <Dialog open={openEditDialog} onClose={() => setOpenEditDialog(false)} maxWidth="sm" fullWidth>
        <DialogTitle>Edit Employee</DialogTitle>
        <DialogContent>
          {selectedEmployee && (
            <Grid container spacing={2} mt={1}>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Name"
                  value={selectedEmployee.name}
                  onChange={(e) => setSelectedEmployee({ ...selectedEmployee, name: e.target.value })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Email"
                  type="email"
                  value={selectedEmployee.email}
                  onChange={(e) => setSelectedEmployee({ ...selectedEmployee, email: e.target.value })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  select
                  label="Role"
                  value={selectedEmployee.role}
                  onChange={(e) => setSelectedEmployee({ ...selectedEmployee, role: e.target.value as 'Manager' | 'Caregiver' })}
                  SelectProps={{
                    native: true,
                  }}
                >
                  <option value="Caregiver">Caregiver</option>
                  <option value="Manager">Manager</option>
                </TextField>
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  select
                  label="Status"
                  value={selectedEmployee.status}
                  onChange={(e) => setSelectedEmployee({ ...selectedEmployee, status: e.target.value as 'Active' | 'Inactive' | 'Suspended' })}
                  SelectProps={{
                    native: true,
                  }}
                >
                  <option value="Active">Active</option>
                  <option value="Inactive">Inactive</option>
                  <option value="Suspended">Suspended</option>
                </TextField>
              </Grid>
            </Grid>
          )}
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenEditDialog(false)}>Cancel</Button>
          <Button variant="contained" onClick={handleEditEmployee}>
            Update Employee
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

export default EmployeeManagement;