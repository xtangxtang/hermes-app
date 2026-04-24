const API = {
  baseURL: '',
  token: '',

  init(baseURL, token) {
    this.baseURL = baseURL.replace(/\/+$/, '')
    this.token = token
  },

  async request(path, options = {}) {
    const url = path.startsWith('http') ? path : `${this.baseURL}${path}`
    const req = {
      ...options,
      headers: {
        'x-token': this.token,
        'Content-Type': 'application/json',
        ...options.headers,
      },
    }

    const res = await fetch(url, req)
    if (!res.ok) {
      if (res.status === 401) throw new Error('Invalid API token')
      if (res.status === 404) throw new Error('Resource not found')
      const text = await res.text()
      throw new Error(`Server error: ${text || res.status}`)
    }
    return res.json()
  },

  // Knowledge Base
  getTree() {
    return this.request('/api/kb/tree').then(r => r.tree)
  },

  getFile(path) {
    return this.request(`/api/kb/file?path=${encodeURIComponent(path)}`)
  },

  search(query, type = 'content', path = null) {
    return this.request('/api/kb/search', {
      method: 'POST',
      body: JSON.stringify({ query, type, path }),
    }).then(r => r.results)
  },

  getSessions(limit = 20) {
    return this.request(`/api/kb/sessions?limit=${limit}`).then(r => r.sessions)
  },

  getStatus() {
    return this.request('/api/status')
  },

  // Terminal
  executeCommand(command, workdir = null, timeout = 30) {
    return this.request('/api/terminal', {
      method: 'POST',
      body: JSON.stringify({ command, workdir, timeout }),
    })
  },
}

export default API
