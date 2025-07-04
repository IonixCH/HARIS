from odoo import http
from odoo.http import request
import json
from werkzeug.exceptions import BadRequest

class AuthController(http.Controller):
    
    @http.route('/api/auth/login', type='json', auth='none', methods=['POST'])
    def login(self, **kwargs):
        """User login"""
        try:
            # Get login data
            params = request.jsonrequest.get('params', {})
            db = params.get('db')
            login = params.get('login')
            password = params.get('password')
            
            if not all([db, login, password]):
                return {'error': 'Missing required fields'}
            
            # Authenticate user
            uid = request.env['res.users'].authenticate(db, login, password, {})
            
            if uid:
                # Get user data
                user = request.env['res.users'].browse(uid)
                
                # Create session
                session = request.session
                session.authenticate(db, login, password)
                
                return {
                    'result': {
                        'uid': uid,
                        'user_context': user.context_get(),
                        'session_id': session.sid,
                        'name': user.name,
                        'email': user.email,
                        'employee_id': user.employee_id.id if user.employee_id else False,
                    }
                }
            else:
                return {'error': 'Invalid credentials'}
                
        except Exception as e:
            return {'error': str(e)}
    
    @http.route('/api/auth/logout', type='json', auth='user', methods=['POST'])
    def logout(self, **kwargs):
        """User logout"""
        try:
            # Destroy session
            request.session.destroy(keep_db=True)
            
            return {
                'result': {
                    'message': 'Logged out successfully'
                }
            }
            
        except Exception as e:
            return {'error': str(e)}
    
    @http.route('/api/auth/me', type='json', auth='user', methods=['GET'])
    def get_current_user(self, **kwargs):
        """Get current user information"""
        try:
            user = request.env.user
            
            return {
                'result': {
                    'uid': user.id,
                    'name': user.name,
                    'email': user.email,
                    'employee_id': user.employee_id.id if user.employee_id else False,
                    'employee_name': user.employee_id.name if user.employee_id else None,
                    'department_id': user.employee_id.department_id.id if user.employee_id and user.employee_id.department_id else False,
                    'department_name': user.employee_id.department_id.name if user.employee_id and user.employee_id.department_id else None,
                }
            }
            
        except Exception as e:
            return {'error': str(e)}
    
    @http.route('/api/auth/check', type='json', auth='user', methods=['GET'])
    def check_auth(self, **kwargs):
        """Check if user is authenticated"""
        try:
            user = request.env.user
            
            if user.id == request.env.ref('base.public_user').id:
                return {'error': 'Not authenticated'}
            
            return {
                'result': {
                    'authenticated': True,
                    'uid': user.id,
                    'name': user.name,
                }
            }
            
        except Exception as e:
            return {'error': str(e)} 