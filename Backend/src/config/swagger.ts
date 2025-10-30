const swaggerJsdoc = require('swagger-jsdoc');
import { Express } from 'express';

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'SplitWise API',
      version: '1.0.0',
      description: 'A comprehensive API for expense sharing and group management',
      contact: {
        name: 'SplitWise Team',
        email: 'support@splitwise.com',
      },
      license: {
        name: 'MIT',
        url: 'https://opensource.org/licenses/MIT',
      },
    },
    servers: [
      {
        url: 'http://localhost:5000',
        description: 'Development server',
      },
      {
        url: 'https://api.splitwise.com',
        description: 'Production server',
      },
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
        },
      },
      schemas: {
        User: {
          type: 'object',
          required: ['id', 'email', 'firstName', 'lastName'],
          properties: {
            id: {
              type: 'string',
              description: 'Unique user identifier',
            },
            email: {
              type: 'string',
              format: 'email',
              description: 'User email address',
            },
            firstName: {
              type: 'string',
              description: 'User first name',
            },
            lastName: {
              type: 'string',
              description: 'User last name',
            },
            phone: {
              type: 'string',
              description: 'User phone number',
            },
            createdAt: {
              type: 'string',
              format: 'date-time',
              description: 'User creation timestamp',
            },
            updatedAt: {
              type: 'string',
              format: 'date-time',
              description: 'User last update timestamp',
            },
          },
        },
        Expense: {
          type: 'object',
          required: ['id', 'title', 'amount', 'paidBy', 'groupId'],
          properties: {
            id: {
              type: 'string',
              description: 'Unique expense identifier',
            },
            title: {
              type: 'string',
              description: 'Expense title/description',
            },
            amount: {
              type: 'number',
              format: 'float',
              description: 'Expense amount',
            },
            category: {
              type: 'string',
              description: 'Expense category',
            },
            paidBy: {
              type: 'string',
              description: 'User ID who paid the expense',
            },
            groupId: {
              type: 'string',
              description: 'Group ID this expense belongs to',
            },
            participants: {
              type: 'array',
              items: {
                type: 'string',
              },
              description: 'List of participant user IDs',
            },
            createdAt: {
              type: 'string',
              format: 'date-time',
              description: 'Expense creation timestamp',
            },
          },
        },
        Group: {
          type: 'object',
          required: ['id', 'name', 'createdBy'],
          properties: {
            id: {
              type: 'string',
              description: 'Unique group identifier',
            },
            name: {
              type: 'string',
              description: 'Group name',
            },
            description: {
              type: 'string',
              description: 'Group description',
            },
            createdBy: {
              type: 'string',
              description: 'User ID who created the group',
            },
            members: {
              type: 'array',
              items: {
                type: 'string',
              },
              description: 'List of member user IDs',
            },
            createdAt: {
              type: 'string',
              format: 'date-time',
              description: 'Group creation timestamp',
            },
          },
        },
        AuthResponse: {
          type: 'object',
          properties: {
            success: {
              type: 'boolean',
              description: 'Whether the operation was successful',
            },
            message: {
              type: 'string',
              description: 'Response message',
            },
            data: {
              type: 'object',
              properties: {
                user: {
                  $ref: '#/components/schemas/User',
                },
                accessToken: {
                  type: 'string',
                  description: 'JWT access token',
                },
                refreshToken: {
                  type: 'string',
                  description: 'JWT refresh token',
                },
              },
            },
          },
        },
        Error: {
          type: 'object',
          properties: {
            success: {
              type: 'boolean',
              example: false,
            },
            message: {
              type: 'string',
              description: 'Error message',
            },
            errors: {
              type: 'array',
              items: {
                type: 'string',
              },
              description: 'List of validation errors',
            },
          },
        },
      },
    },
    security: [
      {
        bearerAuth: [],
      },
    ],
  },
  apis: ['./src/routes/*.ts'], // Path to the API docs
};

const specs = swaggerJsdoc(options);

export default specs;
