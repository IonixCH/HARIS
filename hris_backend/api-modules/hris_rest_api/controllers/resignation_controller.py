from odoo import http
from odoo.http import request
import json
import base64
from werkzeug.exceptions import BadRequest
from datetime import datetime

class ResignationController(http.Controller):
    
    @http.route('/api/resignation/submit', type='json', auth='user', methods=['POST'])
    def submit_resignation(self, **kwargs):
        """Submit resignation request"""
        try:
            # Get data from request
            params = request.jsonrequest.get('params', {})
            args = params.get('args', [])
            
            if not args:
                return {'error': 'No data provided'}
            
            resignation_data = args[0]
            
            # Validate required fields
            required_fields = ['department_id', 'resignation_letter', 'submission_date', 'resign_date']
            for field in required_fields:
                if field not in resignation_data:
                    return {'error': f'Missing required field: {field}'}
            
            # Create resignation record
            resignation_model = request.env['hr.resignation']
            
            # Convert dates
            submission_date = datetime.fromisoformat(resignation_data['submission_date'].replace('Z', '+00:00'))
            resign_date = datetime.fromisoformat(resignation_data['resign_date'].replace('Z', '+00:00'))
            
            # Create resignation
            resignation = resignation_model.create({
                'department_id': resignation_data['department_id'],
                'resignation_letter': resignation_data['resignation_letter'],
                'submission_date': submission_date,
                'resign_date': resign_date,
                'state': 'draft',
                'employee_id': request.env.user.employee_id.id if request.env.user.employee_id else False,
            })
            
            return {
                'result': resignation.id,
                'message': 'Resignation submitted successfully'
            }
            
        except Exception as e:
            return {'error': str(e)}
    
    @http.route('/api/departments', type='json', auth='user', methods=['POST'])
    def get_departments(self, **kwargs):
        """Get all departments"""
        try:
            department_model = request.env['hr.department']
            departments = department_model.search_read(
                [],
                ['name', 'id']
            )
            
            return {
                'result': departments
            }
            
        except Exception as e:
            return {'error': str(e)}
    
    @http.route('/api/departments/search', type='json', auth='user', methods=['POST'])
    def search_department(self, **kwargs):
        """Search department by name"""
        try:
            params = request.jsonrequest.get('params', {})
            args = params.get('args', [])
            
            if not args:
                return {'error': 'No search criteria provided'}
            
            domain = args[0]
            department_model = request.env['hr.department']
            department_ids = department_model.search(domain)
            
            return {
                'result': department_ids.ids
            }
            
        except Exception as e:
            return {'error': str(e)}
    
    @http.route('/api/attachment/upload', type='http', auth='user', methods=['POST'], csrf=False)
    def upload_attachment(self, **kwargs):
        """Upload file attachment"""
        try:
            # Get file from request
            file = request.httprequest.files.get('file')
            if not file:
                return json.dumps({'error': 'No file provided'})
            
            # Get additional data
            name = kwargs.get('name', file.filename)
            res_model = kwargs.get('res_model', 'hr.resignation')
            
            # Read file content
            file_content = file.read()
            
            # Create attachment
            attachment_model = request.env['ir.attachment']
            attachment = attachment_model.create({
                'name': name,
                'datas': base64.b64encode(file_content),
                'res_model': res_model,
                'res_id': 0,  # Will be updated when resignation is created
            })
            
            return json.dumps({
                'result': {
                    'id': attachment.id,
                    'name': attachment.name
                }
            })
            
        except Exception as e:
            return json.dumps({'error': str(e)})
    
    @http.route('/api/resignation/list', type='json', auth='user', methods=['POST'])
    def list_resignations(self, **kwargs):
        """Get user's resignation requests"""
        try:
            resignation_model = request.env['hr.resignation']
            
            # Get user's resignations
            domain = []
            if request.env.user.employee_id:
                domain.append(('employee_id', '=', request.env.user.employee_id.id))
            
            resignations = resignation_model.search_read(
                domain,
                ['id', 'department_id', 'submission_date', 'resign_date', 'state', 'resignation_letter']
            )
            
            return {
                'result': resignations
            }
            
        except Exception as e:
            return {'error': str(e)}
    
    @http.route('/api/resignation/<int:resignation_id>', type='json', auth='user', methods=['GET'])
    def get_resignation(self, resignation_id, **kwargs):
        """Get specific resignation details"""
        try:
            resignation_model = request.env['hr.resignation']
            resignation = resignation_model.browse(resignation_id)
            
            if not resignation.exists():
                return {'error': 'Resignation not found'}
            
            # Check if user has access to this resignation
            if request.env.user.employee_id and resignation.employee_id != request.env.user.employee_id:
                return {'error': 'Access denied'}
            
            return {
                'result': {
                    'id': resignation.id,
                    'department_id': resignation.department_id.id,
                    'department_name': resignation.department_id.name,
                    'submission_date': resignation.submission_date.isoformat() if resignation.submission_date else None,
                    'resign_date': resignation.resign_date.isoformat() if resignation.resign_date else None,
                    'state': resignation.state,
                    'resignation_letter': resignation.resignation_letter.id if resignation.resignation_letter else None,
                }
            }
            
        except Exception as e:
            return {'error': str(e)} 