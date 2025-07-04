# HRIS REST API

API untuk menghubungkan frontend Flutter dengan backend Odoo HRIS.

## Setup

1. Pastikan module `hris_rest_api` sudah terinstall di Odoo
2. Restart Odoo server
3. Pastikan CORS sudah dikonfigurasi dengan benar

## Endpoints

### Authentication

#### POST /api/auth/login
Login user ke sistem
```json
{
  "jsonrpc": "2.0",
  "method": "call",
  "params": {
    "db": "hris_db",
    "login": "user@example.com",
    "password": "password"
  }
}
```

#### POST /api/auth/logout
Logout user dari sistem
```json
{
  "jsonrpc": "2.0",
  "method": "call",
  "params": {}
}
```

#### GET /api/auth/me
Mendapatkan informasi user yang sedang login

#### GET /api/auth/check
Cek status autentikasi user

### Departments

#### POST /api/departments
Mendapatkan semua department
```json
{
  "jsonrpc": "2.0",
  "method": "call",
  "params": {
    "model": "hr.department",
    "method": "search_read",
    "args": [],
    "kwargs": {
      "fields": ["name"]
    }
  }
}
```

#### POST /api/departments/search
Mencari department berdasarkan nama
```json
{
  "jsonrpc": "2.0",
  "method": "call",
  "params": {
    "model": "hr.department",
    "method": "search",
    "args": [[["name", "=", "Engineering"]]],
    "kwargs": {}
  }
}
```

### Resignation

#### POST /api/resignation/submit
Submit resignation request
```json
{
  "jsonrpc": "2.0",
  "method": "call",
  "params": {
    "model": "hr.resignation",
    "method": "create",
    "args": [{
      "department_id": 1,
      "resignation_letter": 123,
      "submission_date": "2024-01-15T00:00:00Z",
      "resign_date": "2024-02-15T00:00:00Z",
      "state": "draft"
    }],
    "kwargs": {}
  }
}
```

#### POST /api/resignation/list
Mendapatkan daftar resignation user

#### GET /api/resignation/{id}
Mendapatkan detail resignation berdasarkan ID

### File Upload

#### POST /api/attachment/upload
Upload file attachment
- Method: POST
- Content-Type: multipart/form-data
- Parameters:
  - file: File yang akan diupload
  - name: Nama file (optional)
  - res_model: Model yang terkait (default: hr.resignation)

## CORS Configuration

API sudah dikonfigurasi untuk mendukung CORS dengan:
- Access-Control-Allow-Origin: *
- Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS
- Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With

## Error Handling

Semua endpoint mengembalikan response dalam format:
```json
{
  "result": "data" // jika sukses
}
```

atau

```json
{
  "error": "error message" // jika gagal
}
```

## Security

- Semua endpoint kecuali login memerlukan autentikasi
- File upload dibatasi hanya untuk user yang terautentikasi
- Access control untuk data resignation (user hanya bisa akses data miliknya sendiri)
