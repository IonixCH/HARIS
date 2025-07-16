import json
import logging
from datetime import datetime, timedelta
from odoo import http #type: ignore
from odoo.http import request # type: ignore
import werkzeug.wrappers
from .session_manager import session_manager

_logger = logging.getLogger(__name__)

class AuthController(http.Controller):
    
    def _cors_headers(self):
        """Return CORS headers for API responses"""
        return {
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
            'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Requested-With',
            'Access-Control-Max-Age': '86400',
        }
    
    def _json_response(self, data=None, success=True, message="", status=200):
        """Standard JSON response format"""
        response_data = {
            'success': success,
            'message': message,
            'data': data,
            'timestamp': datetime.now().isoformat()
        }
        
        response = request.make_response(
            json.dumps(response_data, default=str),
            headers={
                'Content-Type': 'application/json',
                **self._cors_headers()
            }
        )
        response.status_code = status
        return response
    
    def _error_response(self, message, status=400):
        """Standard error response"""
        return self._json_response(
            data=None,
            success=False,
            message=message,
            status=status
        )

    @http.route('/api/auth/login', type='http', auth='none', methods=['POST', 'OPTIONS'], csrf=False)
    def login(self):
        """Login endpoint with proper session management"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # Get request data
            data = json.loads(request.httprequest.data.decode('utf-8'))
            username = data.get('username') or data.get('email')
            password = data.get('password')
            
            if not username or not password:
                return self._error_response("Username and password are required", 400)
            
            # Authenticate using Odoo's standard method
            try:
                uid = request.session.authenticate(request.session.db, username, password)
                
                if uid:
                    # Get user info
                    user = request.env['res.users'].sudo().browse(uid)
                    employee = request.env['hr.employee'].sudo().search([('user_id', '=', user.id)], limit=1)
                    
                    # If employee doesn't exist, create one automatically
                    if not employee:
                        _logger.info(f"Creating employee record for user: {user.login}")
                        try:
                            # Get default company
                            default_company = request.env['res.company'].sudo().search([], limit=1)
                            if not default_company:
                                default_company = request.env.ref('base.main_company')
                            
                            # Create resource first
                            resource = request.env['resource.resource'].sudo().create({
                                'name': user.name,
                                'user_id': user.id,
                                'company_id': default_company.id,
                            })
                            
                            # Create employee record
                            employee = request.env['hr.employee'].sudo().create({
                                'name': user.name,
                                'user_id': user.id,
                                'work_email': user.email,
                                'company_id': default_company.id,
                                'resource_id': resource.id,
                            })
                            _logger.info(f"Employee created successfully with ID: {employee.id}")
                        except Exception as emp_error:
                            _logger.error(f"Failed to create employee: {str(emp_error)}")
                            # Continue with login even if employee creation fails
                    
                    # Create session data and store it properly
                    session_token = request.session.sid
                    
                    # Store session data in our session manager
                    try:
                        session_manager.store_session(session_token, uid)
                        _logger.info(f"Session stored in manager for user {user.login} with token: {session_token}")
                        
                        # Also store in Odoo session for compatibility
                        request.session['user_id'] = uid
                        request.session['login_time'] = datetime.now().isoformat()
                        request.session.save()
                    except Exception as session_error:
                        _logger.error(f"Error saving session: {str(session_error)}")
                    
                    user_data = {
                        'user_id': uid,
                        'username': user.login,
                        'name': user.name,
                        'email': user.email,
                        'session_token': session_token,
                        'login_time': datetime.now().isoformat(),
                        'employee_id': employee.id if employee else None,
                        'employee_name': employee.name if employee else None,
                        'department': employee.department_id.name if employee and employee.department_id else None,
                        'job_title': employee.job_id.name if employee and employee.job_id else None,
                    }
                    
                    # Return response with session cookie set
                    response = self._json_response(
                        data=user_data,
                        message="Login successful"
                    )
                    
                    # Set session_id cookie untuk digunakan di request selanjutnya
                    response.set_cookie(
                        'session_id', 
                        session_token, 
                        max_age=60*60*24*7,  # 7 days
                        httponly=False,  # Allow JS access
                        secure=False,  # For development
                        samesite='Lax'
                    )
                    
                    return response
                else:
                    return self._error_response("Invalid username or password", 401)
                    
            except Exception as e:
                _logger.error(f"Authentication error: {str(e)}")
                return self._error_response("Authentication failed", 401)
                
        except json.JSONDecodeError:
            return self._error_response("Invalid JSON data", 400)
        except Exception as e:
            _logger.error(f"Login error: {str(e)}")
            return self._error_response("Internal server error", 500)

    @http.route('/api/auth/logout', type='http', auth='none', methods=['POST', 'OPTIONS'], csrf=False)
    def logout(self):
        """Logout endpoint"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # Get session token from Authorization header
            auth_header = request.httprequest.headers.get('Authorization', '')
            if auth_header.startswith('Bearer '):
                session_token = auth_header.replace('Bearer ', '')
                
                # Remove from our session manager
                session_manager.remove_session(session_token)
                
                # Try to invalidate the session if token exists
                try:
                    if hasattr(request, 'session') and request.session:
                        request.session.logout()
                except:
                    pass  # Ignore errors during logout
            
            return self._json_response(message="Logout successful")
        except Exception as e:
            _logger.error(f"Logout error: {str(e)}")
            # Still return success even if error occurred
            return self._json_response(message="Logout completed")

    @http.route('/api/auth/profile', type='http', auth='none', methods=['GET', 'OPTIONS'], csrf=False)
    def get_profile(self):
        """Get current user profile"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # Get session token from Authorization header
            auth_header = request.httprequest.headers.get('Authorization', '')
            if not auth_header.startswith('Bearer '):
                return self._error_response("Session token required", 401)
            
            session_token = auth_header.replace('Bearer ', '')
            _logger.info(f"Profile request with token: {session_token}")
            
            # Check if session exists in our session manager
            uid = session_manager.get_user_id(session_token)
            if not uid:
                return self._error_response("Invalid or expired session", 401)
            
            try:
                # Get user by UID from session
                user = request.env['res.users'].sudo().browse(uid)
                if not user.exists():
                    return self._error_response("User not found", 404)
                
                employee = request.env['hr.employee'].sudo().search([('user_id', '=', user.id)], limit=1)
                
                profile_data = {
                    'user_id': user.id,
                    'username': user.login,
                    'name': user.name,
                    'email': user.email,
                    'session_token': session_token,
                    'employee_id': employee.id if employee else None,
                    'employee_name': employee.name if employee else None,
                    'department': employee.department_id.name if employee and employee.department_id else None,
                    'job_title': employee.job_id.name if employee and employee.job_id else None,
                    'work_phone': employee.work_phone if employee else None,
                    'mobile_phone': employee.mobile_phone if employee else None,
                    'phone': user.partner_id.phone if user.partner_id else None,
                    'work_email': employee.work_email if employee else None,
                    'manager': employee.parent_id.name if employee and employee.parent_id else None,
                    'last_login': user.login_date.isoformat() if user.login_date else None,
                }
                
                return self._json_response(
                    data=profile_data,
                    message="Profile retrieved successfully"
                )
                    
            except Exception as e:
                _logger.error(f"Profile lookup error: {str(e)}")
                return self._error_response("Failed to retrieve profile", 500)
            
        except Exception as e:
            _logger.error(f"Profile error: {str(e)}")
            return self._error_response("Failed to retrieve profile", 500)

    @http.route('/api/auth/register', type='http', auth='none', methods=['POST', 'OPTIONS'], csrf=False)
    def register(self):
        """Register new user endpoint"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # Get request data
            data = json.loads(request.httprequest.data.decode('utf-8'))
            username = data.get('username')
            email = data.get('email')
            password = data.get('password')
            name = data.get('name')
            confirm_password = data.get('confirm_password')
            phone = data.get('phone')
            
            # Validate required fields
            if not all([username, email, password, name]):
                return self._error_response("Username, email, password, and name are required", 400)
            
            # Validate password confirmation
            if confirm_password and password != confirm_password:
                return self._error_response("Password and confirm password do not match", 400)
            
            # Validate email format
            import re
            email_pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
            if not re.match(email_pattern, email):
                return self._error_response("Invalid email format", 400)
            
            # Check if user already exists
            existing_user_by_login = request.env['res.users'].sudo().search([('login', '=', username)], limit=1)
            existing_user_by_email = request.env['res.users'].sudo().search([('email', '=', email)], limit=1)
            
            if existing_user_by_login:
                return self._error_response("Username already exists", 409)
            if existing_user_by_email:
                return self._error_response("Email already exists", 409)
            
            # Create new user - SUPER SIMPLE APPROACH
            try:
                _logger.info(f"Register data: username={username}, email={email}, phone={phone}, name={name}")
                _logger.info(f"Creating user with username: {username}, email: {email}")
                
                # Get default company
                default_company = request.env['res.company'].sudo().search([], limit=1)
                if not default_company:
                    return self._error_response("No company found in system", 500)
                
                # Create user using SQL directly to bypass all Odoo hooks and auto-creations
                with request.env.cr.savepoint():
                    # First create partner record
                    request.env.cr.execute("""
                        INSERT INTO res_partner (name, email, phone, is_company, company_id, create_date, write_date)
                        VALUES (%s, %s, %s, false, %s, NOW(), NOW())
                        RETURNING id
                    """, (name, email, phone, default_company.id))
                    
                    partner_id = request.env.cr.fetchone()[0]
                    _logger.info(f"Partner created with ID: {partner_id}")
                    
                    # Then create user record (res_users doesn't have 'name' column, it uses partner.name)
                    request.env.cr.execute("""
                        INSERT INTO res_users (
                            login, password, partner_id, active, 
                            company_id, create_date, write_date, notification_type
                        )
                        VALUES (%s, %s, %s, true, %s, NOW(), NOW(), 'email')
                        RETURNING id
                    """, (username, password, partner_id, default_company.id))
                    
                    user_id = request.env.cr.fetchone()[0]
                    _logger.info(f"User created with ID: {user_id}")
                    
                    # Add user to company
                    request.env.cr.execute("""
                        INSERT INTO res_company_users_rel (user_id, cid)
                        VALUES (%s, %s)
                    """, (user_id, default_company.id))
                    
                    # Create resource for employee
                    request.env.cr.execute("""
                        INSERT INTO resource_resource (
                            name, user_id, company_id, active, tz,
                            create_date, write_date, resource_type, time_efficiency
                        )
                        VALUES (%s, %s, %s, true, 'Asia/Jakarta', NOW(), NOW(), 'user', 100)
                        RETURNING id
                    """, (name, user_id, default_company.id))
                    
                    resource_id = request.env.cr.fetchone()[0]
                    _logger.info(f"Resource created with ID: {resource_id}")
                    
                    # Create employee record automatically
                    request.env.cr.execute("""
                        INSERT INTO hr_employee (
                            name, user_id, work_email, work_phone, company_id, resource_id,
                            active, employee_type, create_date, write_date
                        )
                        VALUES (%s, %s, %s, %s, %s, %s, true, 'employee', NOW(), NOW())
                        RETURNING id
                    """, (name, user_id, email, phone, default_company.id, resource_id))
                    
                    employee_id = request.env.cr.fetchone()[0]
                    _logger.info(f"Employee created with ID: {employee_id}")
                    
                    _logger.info(f"User registered successfully: {username} (ID: {user_id}, Employee ID: {employee_id})")
                
                # Return success response
                user_data = {
                    'user_id': user_id,
                    'username': username,
                    'name': name,
                    'email': email,
                    'phone': phone, 
                    'employee_id': employee_id,
                    'created_at': datetime.now().isoformat(),
                }
                
                return self._json_response(
                    data=user_data,
                    message="User registered successfully"
                )
                
            except Exception as e:
                _logger.error(f"User creation error: {str(e)}")
                return self._error_response(f"Failed to create user: {str(e)}", 500)
                
        except json.JSONDecodeError:
            return self._error_response("Invalid JSON data", 400)
        except Exception as e:
            _logger.error(f"Registration error: {str(e)}")
            return self._error_response("Internal server error", 500)

    @http.route('/api/auth/change-password', type='http', auth='none', methods=['POST', 'OPTIONS'], csrf=False)
    def change_password(self):
        """Change user password endpoint"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # Get session token from Authorization header
            auth_header = request.httprequest.headers.get('Authorization', '')
            if not auth_header.startswith('Bearer '):
                return self._error_response("Session token required", 401)
            
            session_token = auth_header.replace('Bearer ', '')
            
            # Get request data
            data = json.loads(request.httprequest.data.decode('utf-8'))
            current_password = data.get('current_password')
            new_password = data.get('new_password')
            
            if not current_password or not new_password:
                return self._error_response("Current password and new password are required", 400)
            
            if len(new_password) < 6:
                return self._error_response("New password must be at least 6 characters", 400)
            
            # Validate session and get user
            user_id = session_manager.get_user_id(session_token)
            if not user_id:
                return self._error_response("Invalid or expired session", 401)
            
            try:
                # Get user
                user = request.env['res.users'].sudo().browse(user_id)
                if not user.exists():
                    return self._error_response("User not found", 404)
                
                # Verify current password
                try:
                    uid = request.session.authenticate(request.session.db, user.login, current_password)
                    if not uid:
                        return self._error_response("Current password is incorrect", 401)
                except Exception:
                    return self._error_response("Current password is incorrect", 401)
                
                # Update password
                try:
                    user.sudo().write({'password': new_password})
                    
                    return self._json_response(
                        data={'message': 'Password changed successfully'},
                        message="Password changed successfully"
                    )
                except Exception as e:
                    _logger.error(f"Password update error: {str(e)}")
                    return self._error_response("Failed to update password", 500)
                    
            except Exception as e:
                _logger.error(f"Change password error: {str(e)}")
                return self._error_response("Failed to change password", 500)
            
        except json.JSONDecodeError:
            return self._error_response("Invalid JSON data", 400)
        except Exception as e:
            _logger.error(f"Change password error: {str(e)}")
            return self._error_response("Failed to change password", 500)