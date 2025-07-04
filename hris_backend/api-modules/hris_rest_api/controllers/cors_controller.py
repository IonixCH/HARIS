from odoo import http
from odoo.http import request

class CORSController(http.Controller):
    
    @http.route('/api/<path:path>', type='http', auth='none', methods=['OPTIONS'])
    def handle_cors_preflight(self, path, **kwargs):
        """Handle CORS preflight requests"""
        headers = [
            ('Access-Control-Allow-Origin', '*'),
            ('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS'),
            ('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With'),
            ('Access-Control-Max-Age', '86400'),
        ]
        
        return request.make_response('', headers=headers) 