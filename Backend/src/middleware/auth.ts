import { Request, Response, NextFunction } from 'express';
import { supabase, supabaseJwtSecret } from '../config/database';
import jwt from 'jsonwebtoken';

export interface AuthenticatedRequest extends Request {
  user?: {
    id: string;
    email: string;
  };
}

export const authenticateToken = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const authHeader = req.headers.authorization;
    const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

    if (!token) {
      res.status(401).json({
        success: false,
        message: 'Access token required'
      });
      return;
    }

    // First verify the JWT signature with Supabase secret
    try {
      if (!supabaseJwtSecret) {
        res.status(500).json({
          success: false,
          message: 'JWT secret not configured'
        });
        return;
      }
      
      const decoded = jwt.verify(token, supabaseJwtSecret) as any;
      
      // Then verify with Supabase to ensure token is still valid
      const { data: user, error } = await supabase.auth.getUser(token);
      
      if (error || !user.user) {
        res.status(401).json({
          success: false,
          message: 'Invalid or expired token'
        });
        return;
      }

      // Add user info to request
      req.user = {
        id: user.user.id,
        email: user.user.email!
      };

      next();
    } catch (jwtError) {
      res.status(401).json({
        success: false,
        message: 'Invalid token signature'
      });
      return;
    }
  } catch (error) {
    res.status(401).json({
      success: false,
      message: 'Invalid or expired token'
    });
  }
};

export const optionalAuth = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const authHeader = req.headers.authorization;
    const token = authHeader && authHeader.split(' ')[1];

    if (token) {
      try {
        // Verify JWT signature first
        if (!supabaseJwtSecret) {
          // Continue without authentication for optional auth
          return;
        }
        
        const decoded = jwt.verify(token, supabaseJwtSecret) as any;
        
        // Then verify with Supabase
        const { data: user } = await supabase.auth.getUser(token);
        
        if (user.user) {
          req.user = {
            id: user.user.id,
            email: user.user.email!
          };
        }
      } catch (jwtError) {
        // Continue without authentication for optional auth
      }
    }

    next();
  } catch (error) {
    // Continue without authentication for optional auth
    next();
  }
};
