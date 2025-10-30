import { Router, Request, Response } from 'express';
import { ExpenseService } from '../services/expenseService';
import { ActivityService } from '../services/activityService';
import { authenticateToken, AuthenticatedRequest } from '../middleware/auth';
import { 
  validateExpenseCreation, 
  validateExpenseUpdate,
  handleValidationErrors 
} from '../middleware/validation';
import { asyncHandler } from '../middleware/errorHandler';

const router = Router();

// Create new expense
router.post('/', 
  authenticateToken,
  validateExpenseCreation,
  handleValidationErrors,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const expense = await ExpenseService.createExpense(req.user.id, req.body);
    
    // Log activity with correct message based on participants
    const isShared = req.body.participantIds && req.body.participantIds.length > 1;
    const activityTitle = isShared ? 'Expense Shared' : 'Expense Added';
    const activityDescription = isShared 
      ? `Shared "${req.body.description}" ($${req.body.amount}) with ${req.body.participantIds.length - 1} friend(s)`
      : `Added "${req.body.description}" ($${req.body.amount})`;
    
    await ActivityService.createActivity(
      req.user.id,
      'expense_created',
      activityTitle,
      activityDescription,
      { expense_id: expense.id, amount: req.body.amount, participant_count: req.body.participantIds?.length || 1 }
    );
    
    return res.status(201).json({
      success: true,
      message: 'Expense created successfully',
      data: expense
    });
  })
);

// Get user's expenses
router.get('/', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const expenses = await ExpenseService.getUserExpenses(req.user.id);
    return res.json({
      success: true,
      data: expenses
    });
  })
);

// Get expense by ID
router.get('/:id', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Expense ID is required'
      });
    }
    const expense = await ExpenseService.getExpenseById(id, req.user.id);
    return res.json({
      success: true,
      data: expense
    });
  })
);

// Update expense
router.put('/:id', 
  authenticateToken,
  validateExpenseUpdate,
  handleValidationErrors,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Expense ID is required'
      });
    }
    const expense = await ExpenseService.updateExpense(id, req.user.id, req.body);
    return res.json({
      success: true,
      message: 'Expense updated successfully',
      data: expense
    });
  })
);

// Delete expense
router.delete('/:id', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Expense ID is required'
      });
    }
    await ExpenseService.deleteExpense(id, req.user.id);
    return res.json({
      success: true,
      message: 'Expense deleted successfully'
    });
  })
);

// Get balance summary
router.get('/balance/summary', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const summary = await ExpenseService.getBalanceSummary(req.user.id);
    return res.json({
      success: true,
      data: summary
    });
  })
);

// Settle up with a friend
router.post('/settle-up', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { friendId, amount } = req.body;
    await ExpenseService.settleUp(req.user.id, friendId, amount);
    return res.json({
      success: true,
      message: 'Settlement completed successfully'
    });
  })
);

// Mark expense as paid
router.post('/:id/mark-paid', 
  authenticateToken,
  asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
    if (!req.user?.id) {
      return res.status(401).json({
        success: false,
        message: 'User not authenticated'
      });
    }
    const { id } = req.params;
    if (!id) {
      return res.status(400).json({
        success: false,
        message: 'Expense ID is required'
      });
    }
    const { participantId } = req.body;
    if (!participantId) {
      return res.status(400).json({
        success: false,
        message: 'Participant ID is required'
      });
    }
    await ExpenseService.markExpenseAsPaid(id, participantId, req.user.id);
    return res.json({
      success: true,
      message: 'Expense marked as paid successfully'
    });
  })
);

export default router;