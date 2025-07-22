from odoo import models, fields

class HrAttendance(models.Model):
    _inherit = 'hr.attendance'

    selfie_photo = fields.Binary('Selfie Photo')
    latitude = fields.Char('Latitude')
    longitude = fields.Char('Longitude')