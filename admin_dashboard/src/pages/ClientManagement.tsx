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
} from '@mui/material';
import {
  Add as AddIcon,
  Edit as EditIcon,
  Delete as DeleteIcon,
  Search as SearchIcon,
  Refresh as RefreshIcon,
  Person as PersonIcon,
} from '@mui/icons-material';
import { DataGrid, GridColDef, GridToolbar } from '@mui/x-data-grid';
import { useAuth } from '../contexts/AuthContext';
import { useDashboard } from '../contexts/DashboardContext';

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

const ClientManagement: React.FC = () => {
  const { user } = useAuth();
  const { clients, loading, fetchClients, addClient, updateClient, deleteClient } = useDashboard();
  const [searchTerm, setSearchTerm] = useState('');
  const [openAddDialog, setOpenAddDialog] = useState(false);
  const [openEditDialog, setOpenEditDialog] = useState(false);
  const [selectedClient, setSelectedClient] = useState<Client | null>(null);
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' });

  const [newClient, setNewClient] = useState({
    name: '',
    roomNumber: '',
    primaryDiagnosis: '',
    secondaryDiagnosis: '',
    assignedCaregiver: '',
    admissionDate: new Date().toISOString().split('T')[0],
    status: 'Active' as const,
  });

  useEffect(() => {
    fetchClients();
  }, []);

  const handleAddClient = async () => {
    try {
      await addClient(newClient);
      setSnackbar({ open: true, message: 'Client added successfully', severity: 'success' });
      setOpenAddDialog(false);
      setNewClient({
        name: '',
        roomNumber: '',
        primaryDiagnosis: '',
        secondaryDiagnosis: '',
        assignedCaregiver: '',
        admissionDate: new Date().toISOString().split('T')[0],
        status: 'Active',
      });
      fetchClients();
    } catch (error) {
      setSnackbar({ open: true, message: 'Error adding client', severity: 'error' });
    }
  };

  const handleEditClient = async () => {
    if (!selectedClient) return;
    try {
      await updateClient(selectedClient.id, selectedClient);
      setSnackbar({ open: true, message: 'Client updated successfully', severity: 'success' });
      setOpenEditDialog(false);
      setSelectedClient(null);
      fetchClients();
    } catch (error) {
      setSnackbar({ open: true, message: 'Error updating client', severity: 'error' });
    }
  };

  const handleDeleteClient = async (clientId: string) => {
    if (!window.confirm('Are you sure you want to delete this client?')) return;
    try {
      await deleteClient(clientId);
      setSnackbar({ open: true, message: 'Client deleted successfully', severity: 'success' });
      fetchClients();
    } catch (error) {
      setSnackbar({ open: true, message: 'Error deleting client', severity: 'error' });
    }
  };

  const filteredClients = clients.filter(client =>
    client.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
    client.roomNumber.toLowerCase().includes(searchTerm.toLowerCase()) ||
    client.primaryDiagnosis.toLowerCase().includes(searchTerm.toLowerCase()) ||
    client.assignedCaregiver.toLowerCase().includes(searchTerm.toLowerCase())
  );

  const columns: GridColDef[] = [
    { field: 'name', headerName: 'Name', flex: 1, minWidth: 200 },
    { field: 'roomNumber', headerName: 'Room', flex: 0.5, minWidth: 80 },
    { field: 'primaryDiagnosis', headerName: 'Primary Diagnosis', flex: 1, minWidth: 200 },
    { field: 'secondaryDiagnosis', headerName: 'Secondary Diagnosis', flex: 1, minWidth: 200 },
    { field: 'assignedCaregiver', headerName: 'Assigned Caregiver', flex: 1, minWidth: 200 },
    {
      field: 'status',
      headerName: 'Status',
      flex: 0.5,
      minWidth: 100,
      renderCell: (params) => (
        <Chip
          label={params.value}
          color={params.value === 'Active' ? 'success' : params.value === 'Pending' ? 'warning' : 'default'}
          size="small"
        />
      ),
    },
    { field: 'admissionDate', headerName: 'Admission Date', flex: 0.5, minWidth: 120 },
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
              setSelectedClient(params.row as Client);
              setOpenEditDialog(true);
            }}
          >
            <EditIcon />
          </IconButton>
          <IconButton
            size="small"
            color="error"
            onClick={() => handleDeleteClient(params.row.id)}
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
          Client Management
        </Typography>
        <Box display="flex" gap={2}>
          <Button
            variant="outlined"
            startIcon={<RefreshIcon />}
            onClick={() => fetchClients()}
            disabled={loading}
          >
            Refresh
          </Button>
          <Button
            variant="contained"
            startIcon={<AddIcon />}
            onClick={() => setOpenAddDialog(true)}
          >
            Add Client
          </Button>
        </Box>
      </Box>

      <Grid container spacing={3}>
        <Grid item xs={12} md={3}>
          <Card>
            <CardContent>
              <Box display="flex" alignItems="center" gap={2} mb={2}>
                <PersonIcon color="primary" />
                <Typography variant="h6" gutterBottom>
                  Summary
                </Typography>
              </Box>
              <Box display="flex" flexDirection="column" gap={2}>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Total Clients
                  </Typography>
                  <Typography variant="body2" fontWeight="bold">
                    {clients.length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Active Clients
                  </Typography>
                  <Typography variant="body2" fontWeight="bold" color="success.main">
                    {clients.filter(c => c.status === 'Active').length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Pending Admissions
                  </Typography>
                  <Typography variant="body2" fontWeight="bold" color="warning.main">
                    {clients.filter(c => c.status === 'Pending').length}
                  </Typography>
                </Box>
                <Box display="flex" justifyContent="space-between">
                  <Typography variant="body2" color="textSecondary">
                    Discharged
                  </Typography>
                  <Typography variant="body2" fontWeight="bold">
                    {clients.filter(c => c.status === 'Discharged').length}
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
                  placeholder="Search clients..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  InputProps={{
                    startAdornment: <SearchIcon color="action" />,
                  }}
                />
              </Box>

              <Box height={600}>
                <DataGrid
                  rows={filteredClients}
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

      {/* Add Client Dialog */}
      <Dialog open={openAddDialog} onClose={() => setOpenAddDialog(false)} maxWidth="md" fullWidth>
        <DialogTitle>Add New Client</DialogTitle>
        <DialogContent>
          <Grid container spacing={2} mt={1}>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Client Name"
                value={newClient.name}
                onChange={(e) => setNewClient({ ...newClient, name: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Room Number"
                value={newClient.roomNumber}
                onChange={(e) => setNewClient({ ...newClient, roomNumber: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Primary Diagnosis"
                value={newClient.primaryDiagnosis}
                onChange={(e) => setNewClient({ ...newClient, primaryDiagnosis: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Secondary Diagnosis"
                value={newClient.secondaryDiagnosis}
                onChange={(e) => setNewClient({ ...newClient, secondaryDiagnosis: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Assigned Caregiver"
                value={newClient.assignedCaregiver}
                onChange={(e) => setNewClient({ ...newClient, assignedCaregiver: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Admission Date"
                type="date"
                value={newClient.admissionDate}
                onChange={(e) => setNewClient({ ...newClient, admissionDate: e.target.value })}
                InputLabelProps={{
                  shrink: true,
                }}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth>
                <InputLabel>Status</InputLabel>
                <Select
                  value={newClient.status}
                  label="Status"
                  onChange={(e) => setNewClient({ ...newClient, status: e.target.value as 'Active' | 'Discharged' | 'Pending' })}
                >
                  <MenuItem value="Active">Active</MenuItem>
                  <MenuItem value="Pending">Pending</MenuItem>
                  <MenuItem value="Discharged">Discharged</MenuItem>
                </Select>
              </FormControl>
            </Grid>
          </Grid>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenAddDialog(false)}>Cancel</Button>
          <Button variant="contained" onClick={handleAddClient} disabled={!newClient.name || !newClient.roomNumber}>
            Add Client
          </Button>
        </DialogActions>
      </Dialog>

      {/* Edit Client Dialog */}
      <Dialog open={openEditDialog} onClose={() => setOpenEditDialog(false)} maxWidth="md" fullWidth>
        <DialogTitle>Edit Client</DialogTitle>
        <DialogContent>
          {selectedClient && (
            <Grid container spacing={2} mt={1}>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Client Name"
                  value={selectedClient.name}
                  onChange={(e) => setSelectedClient({ ...selectedClient, name: e.target.value })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Room Number"
                  value={selectedClient.roomNumber}
                  onChange={(e) => setSelectedClient({ ...selectedClient, roomNumber: e.target.value })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Primary Diagnosis"
                  value={selectedClient.primaryDiagnosis}
                  onChange={(e) => setSelectedClient({ ...selectedClient, primaryDiagnosis: e.target.value })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Secondary Diagnosis"
                  value={selectedClient.secondaryDiagnosis}
                  onChange={(e) => setSelectedClient({ ...selectedClient, secondaryDiagnosis: e.target.value })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Assigned Caregiver"
                  value={selectedClient.assignedCaregiver}
                  onChange={(e) => setSelectedClient({ ...selectedClient, assignedCaregiver: e.target.value })}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <TextField
                  fullWidth
                  label="Admission Date"
                  type="date"
                  value={selectedClient.admissionDate}
                  onChange={(e) => setSelectedClient({ ...selectedClient, admissionDate: e.target.value })}
                  InputLabelProps={{
                    shrink: true,
                  }}
                />
              </Grid>
              <Grid item xs={12} sm={6}>
                <FormControl fullWidth>
                  <InputLabel>Status</InputLabel>
                  <Select
                    value={selectedClient.status}
                    label="Status"
                    onChange={(e) => setSelectedClient({ ...selectedClient, status: e.target.value as 'Active' | 'Discharged' | 'Pending' })}
                  >
                    <MenuItem value="Active">Active</MenuItem>
                    <MenuItem value="Pending">Pending</MenuItem>
                    <MenuItem value="Discharged">Discharged</MenuItem>
                  </Select>
                </FormControl>
              </Grid>
            </Grid>
          )}
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenEditDialog(false)}>Cancel</Button>
          <Button variant="contained" onClick={handleEditClient}>
            Update Client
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

export default ClientManagement;