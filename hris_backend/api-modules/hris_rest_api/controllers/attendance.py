import json
import logging
from datetime import datetime, date, timedelta, time
import pytz
from odoo import http
from odoo.http import request
import calendar
from .session_manager import session_manager

_logger = logging.getLogger(__name__)

class AttendanceController(http.Controller):
    
    def _format_time_local(self, dt):
        """Format datetime to local timezone (WIB/Indonesia)"""
        if not dt:
            return ''
        
        # Convert to Indonesia timezone (WIB = UTC+7)
        indonesia_tz = pytz.timezone('Asia/Jakarta')
        
        # If dt is naive (no timezone), assume it's stored in UTC and convert to local
        if dt.tzinfo is None:
            # Assume naive datetime is in UTC, convert to Indonesia timezone
            utc_dt = pytz.utc.localize(dt)
            local_dt = utc_dt.astimezone(indonesia_tz)
        else:
            # If timezone aware, convert to Indonesia timezone
            local_dt = dt.astimezone(indonesia_tz)
        
        # Format as HH:MM AM/PM
        return local_dt.strftime('%I:%M %p')
    
    def _get_current_datetime_local(self):
        """Get current datetime in local timezone"""
        indonesia_tz = pytz.timezone('Asia/Jakarta')
        return datetime.now(indonesia_tz)
    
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
    
    def _get_user_from_session(self):
        """Get user from session using proper authentication"""
        try:
            # First check if there's an Authorization header
            auth_header = request.httprequest.headers.get('Authorization', '')
            if auth_header.startswith('Bearer '):
                session_token = auth_header.replace('Bearer ', '')
                _logger.info(f"Attendance request with token: {session_token}")
                
                # Use our session manager to get user ID
                try:
                    user_id = session_manager.get_user_id(session_token)
                    if user_id:
                        user = request.env['res.users'].sudo().browse(user_id)
                        if user.exists():
                            _logger.info(f"Found user from session manager: {user.name} (ID: {user.id})")
                            return user
                        else:
                            _logger.warning(f"User ID {user_id} from session manager does not exist")
                            # Clean up invalid session
                            session_manager.remove_session(session_token)
                    else:
                        _logger.warning(f"No user found for session token: {session_token}")
                
                    # Fallback: Check if this session token matches current session
                    if hasattr(request, 'session') and request.session.sid == session_token:
                        # Check if user_id is stored in session
                        stored_user_id = request.session.get('user_id')
                        if stored_user_id:
                            user = request.env['res.users'].sudo().browse(stored_user_id)
                            if user.exists():
                                _logger.info(f"Found user from stored session: {user.name} (ID: {user.id})")
                                # Update session manager with this info
                                session_manager.store_session(session_token, stored_user_id)
                                return user
                        
                        # Fallback to session uid
                        if request.session.uid:
                            user = request.env['res.users'].sudo().browse(request.session.uid)
                            if user.exists():
                                _logger.info(f"Found user from session uid: {user.name} (ID: {user.id})")
                                # Update session manager with this info
                                session_manager.store_session(session_token, request.session.uid)
                                return user
                        
                except Exception as e:
                    _logger.error(f"Error finding user for session token: {str(e)}")
            
            # Check if there's a valid session without Authorization header
            if hasattr(request, 'session') and request.session.uid:
                user = request.env['res.users'].sudo().browse(request.session.uid)
                if user.exists():
                    _logger.info(f"Using current session user: {user.name} (ID: {user.id})")
                    return user
            
            # Check for session cookie
            session_id = request.httprequest.cookies.get('session_id')
            if session_id:
                # Try to get session from database
                try:
                    session_store = request.env['ir.http']._get_session_store()
                    session_data = session_store.get(session_id)
                    if session_data and session_data.get('uid'):
                        user = request.env['res.users'].sudo().browse(session_data['uid'])
                        if user.exists():
                            _logger.info(f"Using cookie session user: {user.name} (ID: {user.id})")
                            return user
                except Exception as e:
                    _logger.error(f"Error getting session from cookie: {str(e)}")
                        
        except Exception as e:
            _logger.error(f"Session lookup error: {str(e)}")
            
        return None

    @http.route('/api/attendance/dashboard', type='http', auth='none', methods=['GET', 'OPTIONS'], csrf=False)
    def get_dashboard_data(self):
        """Get attendance dashboard data for current user"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
            
        try:
            # Get user from session
            user = self._get_user_from_session()
            if not user:
                return self._error_response("Authentication required", 401)
            
            # Get current date info
            today = datetime.now().date()
            current_month_start = today.replace(day=1)
            
            # Check if user has employee record
            employee = request.env['hr.employee'].sudo().search([
                ('user_id', '=', user.id)
            ], limit=1)
            
            if not employee:
                # Create basic employee record if not exists
                # Get default company
                default_company = request.env['res.company'].sudo().search([], limit=1)
                if not default_company:
                    default_company = request.env.ref('base.main_company')
                
                # Create resource first
                resource = request.env['resource.resource'].sudo().create({
                    'name': user.name,
                    'user_id': user.id,
                    'company_id': default_company.id,
                    'tz': 'Asia/Jakarta',
                })
                
                employee = request.env['hr.employee'].sudo().create({
                    'name': user.name,
                    'user_id': user.id,
                    'work_email': user.email,
                    'company_id': default_company.id,
                    'resource_id': resource.id,
                })
            
            # Get today's attendance
            today_attendance = request.env['hr.attendance'].sudo().search([
                ('employee_id', '=', employee.id),
                ('check_in', '>=', today.strftime('%Y-%m-%d 00:00:00')),
                ('check_in', '<', (today + timedelta(days=1)).strftime('%Y-%m-%d 00:00:00'))
            ], order='check_in desc', limit=1)
            
            # Calculate current status
            is_checked_in = bool(today_attendance and not today_attendance.check_out)
            check_in_time = self._format_time_local(today_attendance.check_in) if today_attendance and today_attendance.check_in else ''
            check_out_time = self._format_time_local(today_attendance.check_out) if today_attendance and today_attendance.check_out else ''
            
            # Calculate working hours
            working_hours = '00:00:00'
            if today_attendance and today_attendance.check_in:
                if today_attendance.check_out:
                    # Calculate actual working hours using local times
                    check_in = today_attendance.check_in
                    check_out = today_attendance.check_out
                    
                    # Convert to local timezone - both stored as UTC, need to convert to local
                    indonesia_tz = pytz.timezone('Asia/Jakarta')
                    if check_in.tzinfo is None:
                        # Assume stored time is UTC, convert to local
                        check_in_utc = pytz.utc.localize(check_in)
                        check_in = check_in_utc.astimezone(indonesia_tz)
                    else:
                        check_in = check_in.astimezone(indonesia_tz)
                        
                    if check_out.tzinfo is None:
                        # Assume stored time is UTC, convert to local
                        check_out_utc = pytz.utc.localize(check_out)
                        check_out = check_out_utc.astimezone(indonesia_tz)
                    else:
                        check_out = check_out.astimezone(indonesia_tz)
                    
                    duration = check_out - check_in
                    hours = int(duration.total_seconds() // 3600)
                    minutes = int((duration.total_seconds() % 3600) // 60)
                    seconds = int(duration.total_seconds() % 60)
                    working_hours = f"{hours:02d}:{minutes:02d}:{seconds:02d}"
                else:
                    # Calculate current working hours (still checked in)
                    check_in = today_attendance.check_in
                    now = self._get_current_datetime_local()
                    
                    # Convert check_in to local timezone - stored as UTC
                    indonesia_tz = pytz.timezone('Asia/Jakarta')
                    if check_in.tzinfo is None:
                        # Assume stored time is UTC, convert to local
                        check_in_utc = pytz.utc.localize(check_in)
                        check_in = check_in_utc.astimezone(indonesia_tz)
                    else:
                        check_in = check_in.astimezone(indonesia_tz)
                    
                    duration = now - check_in
                    hours = int(duration.total_seconds() // 3600)
                    minutes = int((duration.total_seconds() % 3600) // 60)
                    seconds = int(duration.total_seconds() % 60)
                    working_hours = f"{hours:02d}:{minutes:02d}:{seconds:02d}"
            
            # Get monthly attendance summary
            monthly_attendances = request.env['hr.attendance'].sudo().search([
                ('employee_id', '=', employee.id),
                ('check_in', '>=', current_month_start.strftime('%Y-%m-%d 00:00:00')),
                ('check_in', '<', datetime.now().strftime('%Y-%m-%d 23:59:59'))
            ])
            
            # Calculate attendance statistics
            present_days = len(set(att.check_in.date() for att in monthly_attendances if att.check_in))
            
            # Calculate working days in current month (assuming 5-day work week)
            total_days = calendar.monthrange(today.year, today.month)[1]
            working_days = 0
            for day in range(1, min(total_days + 1, today.day + 1)):  # Only count up to today
                date_check = today.replace(day=day)
                if date_check.weekday() < 5:  # Monday to Friday
                    working_days += 1
            
            absent_days = max(0, working_days - present_days)
            
            # Calculate late arrivals (assuming 9:00 AM is standard time)
            late_days = 0
            standard_time = time(9, 0)  # 9:00 AM
            for attendance in monthly_attendances:
                if attendance.check_in and attendance.check_in.time() > standard_time:
                    late_days += 1
            
            dashboard_data = {
                'user_info': {
                    'name': user.name,
                    'location': 'Office Location'  # This could be fetched from employee record
                },
                'current_status': {
                    'is_checked_in': is_checked_in,
                    'check_in_time': check_in_time,
                    'check_out_time': check_out_time,
                    'working_hours': working_hours
                },
                'monthly_summary': {
                    'present_days': present_days,
                    'absent_days': absent_days,
                    'late_days': late_days,
                    'working_days': working_days
                }
            }
            
            return self._json_response(dashboard_data, message="Dashboard data retrieved successfully")
            
        except Exception as e:
            _logger.error(f"Error getting dashboard data: {str(e)}")
            return self._error_response(f"Error retrieving dashboard data: {str(e)}", 500)

    @http.route('/api/attendance/toggle', type='http', auth='none', methods=['POST', 'OPTIONS'], csrf=False)
    def toggle_checkin_checkout(self):
        """Toggle check-in/check-out for current user"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
            
        try:
            # Get user from session
            user = self._get_user_from_session()
            if not user:
                return self._error_response("Authentication required", 401)
            
            # Get employee record
            employee = request.env['hr.employee'].sudo().search([
                ('user_id', '=', user.id)
            ], limit=1)
            
            if not employee:
                return self._error_response("Employee record not found", 404)
            
            # Check if already checked in today
            today = datetime.now().date()
            existing_attendance = request.env['hr.attendance'].sudo().search([
                ('employee_id', '=', employee.id),
                ('check_in', '>=', today.strftime('%Y-%m-%d 00:00:00')),
                ('check_in', '<', (today + timedelta(days=1)).strftime('%Y-%m-%d 00:00:00')),
                ('check_out', '=', False)
            ], limit=1)
            
            if existing_attendance:
                # Check out
                try:
                    check_out_time = self._get_current_datetime_local()
                    # Convert to UTC for storage
                    check_out_utc = check_out_time.astimezone(pytz.UTC).replace(tzinfo=None)
                    
                    # Check for constraint violations before update
                    if existing_attendance.check_out:
                        return self._error_response("Already checked out for today", 400)
                    
                    # Handle potential constraint violations using proper ORM
                    try:
                        # First, check if this would create a duplicate in overtime table
                        overtime_records = request.env['hr.attendance.overtime'].sudo().search([
                            ('employee_id', '=', employee.id),
                            ('date', '=', today.strftime('%Y-%m-%d'))
                        ])
                        
                        if overtime_records:
                            # Delete existing overtime records to prevent constraint violation
                            overtime_records.unlink()
                        
                        # Update attendance record using ORM
                        existing_attendance.sudo().write({
                            'check_out': check_out_utc
                        })
                        
                        # Commit the transaction
                        request.env.cr.commit()
                        
                    except Exception as constraint_error:
                        _logger.error(f"Constraint error during checkout: {str(constraint_error)}")
                        # Try alternative approach - use raw SQL with proper transaction handling
                        try:
                            request.env.cr.rollback()
                            request.env.cr.execute("""
                                DELETE FROM hr_attendance_overtime 
                                WHERE employee_id = %s AND date = %s
                            """, (employee.id, today.strftime('%Y-%m-%d')))
                            
                            request.env.cr.execute("""
                                UPDATE hr_attendance 
                                SET check_out = %s 
                                WHERE id = %s
                            """, (check_out_utc, existing_attendance.id))
                            request.env.cr.commit()
                        except Exception as sql_error:
                            _logger.error(f"SQL error during checkout: {str(sql_error)}")
                            request.env.cr.rollback()
                            return self._error_response(f"Checkout failed: {str(sql_error)}", 500)
                    
                    # Calculate working hours using local times
                    check_in_local = existing_attendance.check_in
                    if check_in_local.tzinfo is None:
                        # Assume stored time is UTC, convert to local timezone
                        indonesia_tz = pytz.timezone('Asia/Jakarta')
                        check_in_utc = pytz.utc.localize(check_in_local)
                        check_in_local = check_in_utc.astimezone(indonesia_tz)
                    else:
                        check_in_local = check_in_local.astimezone(pytz.timezone('Asia/Jakarta'))
                    
                    duration = check_out_time - check_in_local
                    hours = int(duration.total_seconds() // 3600)
                    minutes = int((duration.total_seconds() % 3600) // 60)
                    seconds = int(duration.total_seconds() % 60)
                    working_hours = f"{hours:02d}:{minutes:02d}:{seconds:02d}"
                    
                    check_out_formatted = self._format_time_local(check_out_time)
                    
                    return self._json_response({
                        'action': 'check_out',
                        'check_out_time': check_out_formatted,
                        'working_hours': working_hours,
                        'is_checked_in': False,
                        'message': f'Successfully checked out at {check_out_formatted}'
                    }, message="Check out successful")
                    
                except Exception as checkout_error:
                    _logger.error(f"Error during checkout: {str(checkout_error)}")
                    # Rollback any failed transaction
                    try:
                        request.env.cr.rollback()
                    except:
                        pass
                    return self._error_response(f"Checkout failed: {str(checkout_error)}", 500)
            else:
                # Check in
                try:
                    check_in_time = self._get_current_datetime_local()
                    # Convert to UTC for storage
                    check_in_utc = check_in_time.astimezone(pytz.UTC).replace(tzinfo=None)
                    
                    # Check for duplicate check-ins
                    duplicate_check = request.env['hr.attendance'].sudo().search([
                        ('employee_id', '=', employee.id),
                        ('check_in', '>=', today.strftime('%Y-%m-%d 00:00:00')),
                        ('check_in', '<', (today + timedelta(days=1)).strftime('%Y-%m-%d 00:00:00')),
                        ('check_out', '=', False)
                    ], limit=1)
                    
                    if duplicate_check:
                        return self._error_response("Already checked in for today", 400)
                    
                    # Create attendance record using ORM
                    try:
                        attendance = request.env['hr.attendance'].sudo().create({
                            'employee_id': employee.id,
                            'check_in': check_in_utc,
                        })
                        
                        # Commit the transaction
                        request.env.cr.commit()
                        
                    except Exception as orm_error:
                        _logger.error(f"ORM error during checkin: {str(orm_error)}")
                        # Try with raw SQL as fallback
                        try:
                            request.env.cr.rollback()
                            request.env.cr.execute("""
                                INSERT INTO hr_attendance (employee_id, check_in, create_date, write_date)
                                VALUES (%s, %s, NOW(), NOW())
                                RETURNING id
                            """, (employee.id, check_in_utc))
                            
                            attendance_id = request.env.cr.fetchone()[0]
                            request.env.cr.commit()
                            
                            # Get the created attendance record
                            attendance = request.env['hr.attendance'].sudo().browse(attendance_id)
                            
                        except Exception as sql_error:
                            _logger.error(f"SQL error during checkin: {str(sql_error)}")
                            request.env.cr.rollback()
                            return self._error_response(f"Checkin failed: {str(sql_error)}", 500)
                    
                    check_in_formatted = self._format_time_local(check_in_time)
                    
                    return self._json_response({
                        'action': 'check_in',
                        'check_in_time': check_in_formatted,
                        'is_checked_in': True,
                        'message': f'Successfully checked in at {check_in_formatted}'
                    }, message="Check in successful")
                        
                except Exception as checkin_error:
                    _logger.error(f"Error during checkin: {str(checkin_error)}")
                    # Rollback any failed transaction
                    try:
                        request.env.cr.rollback()
                    except:
                        pass
                    return self._error_response(f"Checkin failed: {str(checkin_error)}", 500)
                
        except Exception as e:
            _logger.error(f"Error during toggle check-in/out: {str(e)}")
            # Rollback any failed transaction
            try:
                request.env.cr.rollback()
            except:
                pass
            return self._error_response(f"Error during check-in/out: {str(e)}", 500)

    @http.route('/api/attendance/checkin', type='http', auth='user', methods=['POST', 'OPTIONS'], csrf=False)
    def check_in(self):
        """Employee check-in"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # Get request data
            data = json.loads(request.httprequest.data.decode('utf-8'))
            employee_id = data.get('employee_id')
            location = data.get('location')
            notes = data.get('notes', '')
            
            if not employee_id:
                return self._error_response("Employee ID is required", 400)
            
            # Check if employee exists
            employee = request.env['hr.employee'].browse(employee_id)
            if not employee.exists():
                return self._error_response("Employee not found", 404)
            
            # Check if already checked in today
            today = date.today()
            existing_attendance = request.env['hr.attendance'].search([
                ('employee_id', '=', employee_id),
                ('check_out', '=', False),
                ('check_in', '>=', f'{today} 00:00:00'),
                ('check_in', '<=', f'{today} 23:59:59')
            ], limit=1)
            
            if existing_attendance:
                return self._error_response("Employee is already checked in today", 400)
            
            # Create check-in record
            attendance_vals = {
                'employee_id': employee_id,
                'check_in': datetime.now(),
            }
            
            attendance = request.env['hr.attendance'].create(attendance_vals)
            
            return self._json_response(
                data={
                    'id': attendance.id,
                    'employee_name': attendance.employee_id.name,
                    'check_in': attendance.check_in.strftime('%Y-%m-%d %H:%M:%S'),
                    'location': location,
                    'notes': notes,
                },
                message="Check-in successful"
            )
            
        except json.JSONDecodeError:
            return self._error_response("Invalid JSON data", 400)
        except Exception as e:
            _logger.error(f"Check-in error: {str(e)}")
            return self._error_response("Check-in failed", 500)
    
    @http.route('/api/attendance/checkout', type='http', auth='user', methods=['POST', 'OPTIONS'], csrf=False)
    def check_out(self):
        """Employee check-out"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # Get request data
            data = json.loads(request.httprequest.data.decode('utf-8'))
            employee_id = data.get('employee_id')
            location = data.get('location')
            notes = data.get('notes', '')
            
            if not employee_id:
                return self._error_response("Employee ID is required", 400)
            
            # Find active check-in for today
            today = date.today()
            attendance = request.env['hr.attendance'].search([
                ('employee_id', '=', employee_id),
                ('check_out', '=', False),
                ('check_in', '>=', f'{today} 00:00:00'),
                ('check_in', '<=', f'{today} 23:59:59')
            ], limit=1)
            
            if not attendance:
                return self._error_response("No active check-in found for today", 400)
            
            # Update with check-out time
            attendance.write({
                'check_out': datetime.now()
            })
            
            return self._json_response(
                data={
                    'id': attendance.id,
                    'employee_name': attendance.employee_id.name,
                    'check_in': attendance.check_in.strftime('%Y-%m-%d %H:%M:%S'),
                    'check_out': attendance.check_out.strftime('%Y-%m-%d %H:%M:%S'),
                    'worked_hours': attendance.worked_hours,
                    'location': location,
                    'notes': notes,
                },
                message="Check-out successful"
            )
            
        except json.JSONDecodeError:
            return self._error_response("Invalid JSON data", 400)
        except Exception as e:
            _logger.error(f"Check-out error: {str(e)}")
            return self._error_response("Check-out failed", 500)
    
    @http.route('/api/attendance', type='http', auth='user', methods=['GET', 'OPTIONS'], csrf=False)
    def get_attendance(self):
        """Get attendance records"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # Get query parameters
            limit = int(request.httprequest.args.get('limit', 20))
            offset = int(request.httprequest.args.get('offset', 0))
            employee_id = request.httprequest.args.get('employee_id')
            date_from = request.httprequest.args.get('date_from')
            date_to = request.httprequest.args.get('date_to')
            
            # Build domain
            domain = []
            if employee_id:
                domain.append(('employee_id', '=', int(employee_id)))
            if date_from:
                domain.append(('check_in', '>=', f'{date_from} 00:00:00'))
            if date_to:
                domain.append(('check_in', '<=', f'{date_to} 23:59:59'))
            
            # Get attendance records
            attendances = request.env['hr.attendance'].search(domain, limit=limit, offset=offset, order='check_in desc')
            total_count = request.env['hr.attendance'].search_count(domain)
            
            attendance_data = []
            for attendance in attendances:
                attendance_data.append({
                    'id': attendance.id,
                    'employee_name': attendance.employee_id.name,
                    'employee_id': attendance.employee_id.id,
                    'check_in': attendance.check_in.strftime('%Y-%m-%d %H:%M:%S'),
                    'check_out': attendance.check_out.strftime('%Y-%m-%d %H:%M:%S') if attendance.check_out else None,
                    'worked_hours': attendance.worked_hours,
                    'date': attendance.check_in.strftime('%Y-%m-%d'),
                })
            
            return self._json_response(
                data={
                    'attendances': attendance_data,
                    'total_count': total_count,
                    'limit': limit,
                    'offset': offset,
                    'has_more': offset + limit < total_count
                },
                message="Attendance records retrieved successfully"
            )
            
        except Exception as e:
            _logger.error(f"Attendance list error: {str(e)}")
            return self._error_response("Failed to retrieve attendance records", 500)
    
    @http.route('/api/attendance/status/<int:employee_id>', type='http', auth='user', methods=['GET', 'OPTIONS'], csrf=False)
    def get_attendance_status(self, employee_id):
        """Get current attendance status for employee"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            employee = request.env['hr.employee'].browse(employee_id)
            if not employee.exists():
                return self._error_response("Employee not found", 404)
            
            # Check today's attendance
            today = date.today()
            attendance = request.env['hr.attendance'].search([
                ('employee_id', '=', employee_id),
                ('check_in', '>=', f'{today} 00:00:00'),
                ('check_in', '<=', f'{today} 23:59:59')
            ], limit=1, order='check_in desc')
            
            if attendance:
                status_data = {
                    'employee_id': employee_id,
                    'employee_name': employee.name,
                    'is_checked_in': not attendance.check_out,
                    'last_attendance_id': attendance.id,
                    'check_in': attendance.check_in.strftime('%Y-%m-%d %H:%M:%S'),
                    'check_out': attendance.check_out.strftime('%Y-%m-%d %H:%M:%S') if attendance.check_out else None,
                    'worked_hours_today': attendance.worked_hours if attendance.check_out else 0,
                    'status': 'checked_in' if not attendance.check_out else 'checked_out'
                }
            else:
                status_data = {
                    'employee_id': employee_id,
                    'employee_name': employee.name,
                    'is_checked_in': False,
                    'last_attendance_id': None,
                    'check_in': None,
                    'check_out': None,
                    'worked_hours_today': 0,
                    'status': 'not_checked_in'
                }
            
            return self._json_response(
                data=status_data,
                message="Attendance status retrieved successfully"
            )
            
        except Exception as e:
            _logger.error(f"Attendance status error: {str(e)}")
            return self._error_response("Failed to retrieve attendance status", 500)

