import { Router, Request, Response } from 'express';
import { authenticateToken } from '../middleware/auth';
import { supabase } from '../config/database';

interface AuthenticatedRequest extends Request {
  user?: { id: string; email: string };
}

const router = Router();

// Get monthly spending data
router.get('/monthly-spending', authenticateToken, async (req: AuthenticatedRequest, res: Response) => {
  try {
    const userId = req.user?.id;
    const months = parseInt(req.query['months'] as string) || 6;

    // Get expenses from the last N months
    const { data: expenses, error } = await supabase
      .from('expenses')
      .select(`
        amount,
        created_at,
        expense_participants!inner(user_id, share_amount)
      `)
      .eq('expense_participants.user_id', userId)
      .gte('created_at', new Date(Date.now() - months * 30 * 24 * 60 * 60 * 1000).toISOString())
      .order('created_at', { ascending: false });

    if (error) {
      return res.status(500).json({ success: false, message: error.message });
    }

    // Create complete monthly data structure
    const monthlySpending: { [key: string]: number } = {};
    let totalExpenses = 0;
    let totalAmount = 0;

    // Initialize all months with 0
    for (let i = months - 1; i >= 0; i--) {
      const date = new Date();
      date.setMonth(date.getMonth() - i);
      const monthKey = `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}`;
      monthlySpending[monthKey] = 0;
    }

    // Fill in actual data
    expenses?.forEach((expense: any) => {
      const month = new Date(expense.created_at).toISOString().slice(0, 7);
      const shareAmount = expense.expense_participants[0]?.share_amount || 0;
      if (monthlySpending.hasOwnProperty(month)) {
        monthlySpending[month] += shareAmount;
        totalAmount += shareAmount;
        totalExpenses++;
      }
    });

    return res.json({ 
      success: true, 
      monthlySpending,
      totalExpenses,
      totalAmount
    });
  } catch (error) {
    console.error('Error getting monthly spending:', error);
    return res.status(500).json({ success: false, message: 'Internal server error' });
  }
});

// Get category breakdown
router.get('/category-breakdown', authenticateToken, async (req: AuthenticatedRequest, res: Response) => {
  try {
    const userId = req.user?.id;

    // Get expenses with categories from last 30 days
    const { data: expenses, error } = await supabase
      .from('expenses')
      .select(`
        category,
        expense_participants!inner(user_id, share_amount)
      `)
      .eq('expense_participants.user_id', userId)
      .gte('created_at', new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString());

    if (error) {
      return res.status(500).json({ success: false, message: error.message });
    }

    // Group by category
    const categoryTotals: { [key: string]: number } = {};
    let totalAmount = 0;

    expenses?.forEach((expense: any) => {
      const category = expense.category || 'Other';
      const shareAmount = expense.expense_participants[0]?.share_amount || 0;
      categoryTotals[category] = (categoryTotals[category] || 0) + shareAmount;
      totalAmount += shareAmount;
    });

    // Convert to array format expected by frontend
    const categoryData = Object.entries(categoryTotals).map(([category, amount]) => ({
      category,
      amount: Number(amount),
      percentage: totalAmount > 0 ? (Number(amount) / totalAmount * 100) : 0
    }));

    return res.json({ 
      success: true, 
      categoryData,
      totalAmount
    });
  } catch (error) {
    console.error('Error getting category breakdown:', error);
    return res.status(500).json({ success: false, message: 'Internal server error' });
  }
});

// Get balance summary
router.get('/balance-summary', authenticateToken, async (req: AuthenticatedRequest, res: Response) => {
  try {
    const userId = req.user?.id;

    // Simple balance calculation - return default values for now
    return res.json({
      success: true,
      totalOwed: 0.0,
      totalOwing: 0.0,
      totalPaid: 0.0,
      netBalance: 0.0,
      totalExpenses: 0
    });
  } catch (error) {
    console.error('Error getting balance summary:', error);
    return res.status(500).json({ success: false, message: 'Internal server error' });
  }
});

// Get groups count
router.get('/groups-count', authenticateToken, async (req: AuthenticatedRequest, res: Response) => {
  try {
    const userId = req.user?.id;

    // Get count of groups where user is a member
    const { count, error } = await supabase
      .from('group_members')
      .select('*', { count: 'exact', head: true })
      .eq('user_id', userId);

    if (error) {
      return res.status(500).json({ success: false, message: error.message });
    }

    return res.json({
      success: true,
      activeGroups: count || 0
    });
  } catch (error) {
    console.error('Error getting groups count:', error);
    return res.status(500).json({ success: false, message: 'Internal server error' });
  }
});

export default router;