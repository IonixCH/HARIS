from odoo import http
from odoo.http import request
import json

class CORSMiddleware:
    def __init__(self, app):
        self.app = app
    
    def __call__(self, environ, start_response):
        # Handle preflight requests
        if environ['REQUEST_METHOD'] == 'OPTIONS':
            headers = [
                ('Access-Control-Allow-Origin', '*'),
                ('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS'),
                ('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With'),
                ('Access-Control-Max-Age', '86400'),
            ]
            start_response('200 OK', headers)
            return [b'']
        
        # Add CORS headers to all responses
        def custom_start_response(status, headers, exc_info=None):
            headers.extend([
                ('Access-Control-Allow-Origin', '*'),
                ('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS'),
                ('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With'),
            ])
            return start_response(status, headers, exc_info)
        
        return self.app(environ, custom_start_response) 