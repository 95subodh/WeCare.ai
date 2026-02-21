import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import * as cors from 'cors';
import * as express from 'express';
import * as cron from 'node-cron';

// Initialize Firebase Admin
admin.initializeApp();

const db = admin.firestore();
const app = express();

// Enable CORS
app.use(cors({ origin: true }));
app.use(express.json());

/**
 * Generate performance reports for employees
 */
export const generatePerformanceReport = functions.pubsub
  .schedule('0 6 * * *') // Daily at 6 AM
  .timeZone('America/New_York')
  .onRun(async (context) => {
    try {
      const employeesSnapshot = await db.collection('employees').get();
      const reports: any[] = [];

      for (const employeeDoc of employeesSnapshot.docs) {
        const employee = employeeDoc.data();
        const employeeId = employeeDoc.id;

        // Calculate performance metrics for the last 30 days
        const thirtyDaysAgo = new Date();
        thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);
        
        const tasksSnapshot = await db.collection('tasks')
          .where('assignedTo', '==', employeeId)
          .where('createdAt', '>=', thirtyDaysAgo.toISOString())
          .get();

        const totalTasks = tasksSnapshot.size;
        const completedTasks = tasksSnapshot.docs
          .filter(doc => doc.data().status === 'completed').length;
        const missedTasks = tasksSnapshot.docs
          .filter(doc => doc.data().status === 'missed').length;
        
        const completionRate = totalTasks > 0 
          ? Math.round((completedTasks / totalTasks) * 100) 
          : 0;

        const report = {
          employeeId,
          employeeName: employee.name,
          period: 'last_30_days',
          totalTasks,
          completedTasks,
          missedTasks,
          completionRate,
          generatedAt: admin.firestore.Timestamp.now()
        };

        reports.push(report);

        // Update employee performance score
        await db.collection('employees').doc(employeeId).update({
          performanceScore: completionRate,
          lastPerformanceUpdate: admin.firestore.Timestamp.now()
        });
      }

      // Store reports in database
      const batch = db.batch();
      reports.forEach(report => {
        const docRef = db.collection('performance_reports').doc();
        batch.set(docRef, report);
      });
      
      await batch.commit();

      console.log(`Generated performance reports for ${reports.length} employees`);
    } catch (error) {
      console.error('Error generating performance reports:', error);
    }
  });

/**
 * Send task reminders to caregivers
 */
export const sendTaskReminders = functions.pubsub
  .schedule('0 */15 * * * *') // Every 15 minutes
  .onRun(async (context) => {
    try {
      const now = new Date();
      const fifteenMinutesLater = new Date(now.getTime() + 15 * 60 * 1000);

      // Find tasks scheduled within the next 15 minutes
      const tasksSnapshot = await db.collection('tasks')
        .where('status', '==', 'pending')
        .where('scheduledTime', '>=', now.toISOString())
        .where('scheduledTime', '<=', fifteenMinutesLater.toISOString())
        .get();

      const reminders: any[] = [];

      tasksSnapshot.docs.forEach(doc => {
        const task = doc.data();
        reminders.push({
          taskId: doc.id,
          taskTitle: task.title,
          scheduledTime: task.scheduledTime,
          assignedTo: task.assignedTo,
          clientId: task.clientId,
          reminderTime: admin.firestore.Timestamp.now()
        });
      });

      if (reminders.length > 0) {
        // Store reminders (in a real app, this would send push notifications)
        const batch = db.batch();
        reminders.forEach(reminder => {
          const docRef = db.collection('task_reminders').doc();
          batch.set(docRef, reminder);
        });
        await batch.commit();

        console.log(`Created ${reminders.length} task reminders`);
      }
    } catch (error) {
      console.error('Error sending task reminders:', error);
    }
  });

/**
 * Clean up old data
 */
export const cleanupOldData = functions.pubsub
  .schedule('0 2 * * *') // Daily at 2 AM
  .timeZone('America/New_York')
  .onRun(async (context) => {
    try {
      const ninetyDaysAgo = new Date();
      ninetyDaysAgo.setDate(ninetyDaysAgo.getDate() - 90);

      // Clean up old task reminders
      const oldRemindersSnapshot = await db.collection('task_reminders')
        .where('reminderTime', '<', admin.firestore.Timestamp.fromDate(ninetyDaysAgo))
        .get();

      const batch = db.batch();
      oldRemindersSnapshot.docs.forEach(doc => {
        batch.delete(doc.ref);
      });

      await batch.commit();
      console.log(`Cleaned up ${oldRemindersSnapshot.size} old task reminders`);
    } catch (error) {
      console.error('Error cleaning up old data:', error);
    }
  });

/**
 * API endpoint to get analytics data
 */
app.get('/api/analytics/summary', async (req, res) => {
  try {
    const summary = {
      totalEmployees: 0,
      activeEmployees: 0,
      totalClients: 0,
      activeClients: 0,
      totalTasks: 0,
      completedTasks: 0,
      pendingTasks: 0,
      missedTasks: 0,
      completionRate: 0
    };

    // Get employee stats
    const employeesSnapshot = await db.collection('employees').get();
    summary.totalEmployees = employeesSnapshot.size;
    summary.activeEmployees = employeesSnapshot.docs
      .filter(doc => doc.data().status === 'Active').length;

    // Get client stats
    const clientsSnapshot = await db.collection('clients').get();
    summary.totalClients = clientsSnapshot.size;
    summary.activeClients = clientsSnapshot.docs
      .filter(doc => doc.data().status === 'Active').length;

    // Get task stats
    const tasksSnapshot = await db.collection('tasks').get();
    summary.totalTasks = tasksSnapshot.size;
    summary.completedTasks = tasksSnapshot.docs
      .filter(doc => doc.data().status === 'completed').length;
    summary.pendingTasks = tasksSnapshot.docs
      .filter(doc => doc.data().status === 'pending').length;
    summary.missedTasks = tasksSnapshot.docs
      .filter(doc => doc.data().status === 'missed').length;

    summary.completionRate = summary.totalTasks > 0 
      ? Math.round((summary.completedTasks / summary.totalTasks) * 100) 
      : 0;

    res.json(summary);
  } catch (error) {
    console.error('Error fetching analytics summary:', error);
    res.status(500).json({ error: 'Failed to fetch analytics data' });
  }
});

/**
 * API endpoint to get employee performance data
 */
app.get('/api/analytics/employees', async (req, res) => {
  try {
    const employeesSnapshot = await db.collection('employees').get();
    const tasksSnapshot = await db.collection('tasks').get();

    const employees = employeesSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data()
    }));

    const tasks = tasksSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data()
    }));

    const performanceData = employees.map(employee => {
      const employeeTasks = tasks.filter(task => task.assignedTo === employee.id);
      const totalTasks = employeeTasks.length;
      const completedTasks = employeeTasks.filter(task => task.status === 'completed').length;
      const completionRate = totalTasks > 0 ? Math.round((completedTasks / totalTasks) * 100) : 0;

      return {
        id: employee.id,
        name: employee.name,
        role: employee.role,
        status: employee.status,
        totalTasks,
        completedTasks,
        completionRate,
        performanceScore: employee.performanceScore || 0
      };
    });

    res.json(performanceData);
  } catch (error) {
    console.error('Error fetching employee analytics:', error);
    res.status(500).json({ error: 'Failed to fetch employee analytics' });
  }
});

/**
 * API endpoint to get task trends
 */
app.get('/api/analytics/trends', async (req, res) => {
  try {
    const days = parseInt(req.query.days as string) || 7;
    const endDate = new Date();
    const startDate = new Date();
    startDate.setDate(endDate.getDate() - days);

    const tasksSnapshot = await db.collection('tasks')
      .where('createdAt', '>=', startDate.toISOString())
      .get();

    const tasks = tasksSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data()
    }));

    const trends = [];
    for (let i = 0; i < days; i++) {
      const date = new Date(startDate);
      date.setDate(startDate.getDate() + i);
      const dateStr = date.toISOString().split('T')[0];

      const dayTasks = tasks.filter(task => 
        task.createdAt.startsWith(dateStr) || 
        (task.completedTime && task.completedTime.startsWith(dateStr))
      );

      trends.push({
        date: date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
        tasksCompleted: dayTasks.filter(t => t.status === 'completed').length,
        tasksPending: dayTasks.filter(t => t.status === 'pending').length,
        tasksMissed: dayTasks.filter(t => t.status === 'missed').length
      });
    }

    res.json(trends);
  } catch (error) {
    console.error('Error fetching task trends:', error);
    res.status(500).json({ error: 'Failed to fetch task trends' });
  }
});

// Export the Express app as a Cloud Function
export const api = functions.https.onRequest(app);