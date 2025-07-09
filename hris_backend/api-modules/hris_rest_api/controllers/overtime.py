import json
import logging
from datetime import datetime
from odoo import http
from odoo.http import request

_logger = logging.getLogger(__name__)

class OvertimeController(http.Controller):
    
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
    
    @http.route('/api/overtime', type='http', auth='public', methods=['GET', 'OPTIONS'], csrf=False)
    def get_overtime_requests(self):
        """Get overtime requests"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # Get query parameters
            limit = int(request.httprequest.args.get('limit', 20))
            offset = int(request.httprequest.args.get('offset', 0))
            employee_id = request.httprequest.args.get('employee_id')
            
            # Build domain
            domain = []
            if employee_id:
                domain.append(('employee_id', '=', int(employee_id)))
            
            # For now, we'll use a simple model. You might need to create a custom overtime model
            # or use hr.attendance with overtime fields
            overtime_requests = []
            
            return self._json_response(
                data={
                    'overtime_requests': overtime_requests,
                    'total_count': 0,
                    'limit': limit,
                    'offset': offset,
                    'has_more': False
                },
                message="Overtime requests retrieved successfully"
            )
            
        except Exception as e:
            _logger.error(f"Overtime list error: {str(e)}")
            return self._error_response("Failed to retrieve overtime requests", 500)
    
    @http.route('/api/overtime', type='http', auth='public', methods=['POST'], csrf=False)
    def create_overtime_request(self):
        """Create new overtime request"""
        try:
            # Get request data
            data = json.loads(request.httprequest.data.decode('utf-8'))
            
            required_fields = ['employee_id', 'department_id', 'date', 'hours', 'reason']
            for field in required_fields:
                if field not in data:
                    return self._error_response(f"Field '{field}' is required", 400)
            
            # Validate date
            try:
                overtime_date = datetime.strptime(data['date'], '%Y-%m-%d').date()
            except ValueError:
                return self._error_response("Invalid date format. Use YYYY-MM-DD", 400)
            
            # Validate hours
            try:
                hours = float(data['hours'])
                if hours <= 0:
                    return self._error_response("Hours must be greater than 0", 400)
            except ValueError:
                return self._error_response("Invalid hours format", 400)
            
            # For demonstration, we'll create a simple record
            # In a real implementation, you'd create a proper overtime model
            overtime_vals = {
                'employee_id': data['employee_id'],
                'department_id': data['department_id'],
                'date': overtime_date,
                'hours': hours,
                'reason': data['reason'],
                'state': data.get('state', 'draft'),
                'create_date': datetime.now(),
            }
            
            # Since we don't have a dedicated overtime model yet, 
            # we'll just log this and return success
            _logger.info(f"Overtime request created: {overtime_vals}")
            
            return self._json_response(
                data={
                    'id': 1,  # Mock ID
                    'employee_id': data['employee_id'],
                    'department_id': data['department_id'],
                    'date': data['date'],
                    'hours': hours,
                    'reason': data['reason'],
                    'state': 'draft',
                    'message': 'Overtime request submitted successfully'
                },
                message="Overtime request created successfully"
            )
            
        except json.JSONDecodeError:
            return self._error_response("Invalid JSON data", 400)
        except Exception as e:
            _logger.error(f"Create overtime error: {str(e)}")
            return self._error_response("Failed to create overtime request", 500)
    
    @http.route('/api/overtime/<int:overtime_id>/approve', type='http', auth='public', methods=['POST', 'OPTIONS'], csrf=False)
    def approve_overtime(self, overtime_id):
        """Approve overtime request"""
        if request.httprequest.method == 'OPTIONS':
            return request.make_response('', headers=self._cors_headers())
        
        try:
            # For demonstration purposes
            return self._json_response(
                data={'id': overtime_id, 'state': 'approved'},
                message="Overtime request approved successfully"
            )
            
        except Exception as e:
            _logger.error(f"Approve overtime error: {str(e)}")
            return self._error_response("Failed to approve overtime request", 500)

