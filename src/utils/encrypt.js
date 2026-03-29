/**
 * 签名工具类
 * 特点：减少循环、统一编码、支持批量处理
 */
class OptimizedSignature {
  constructor(options = {}) {
    this.defaultOptions = {
      filterEmpty: true,
      ignoreKeys: ['sign', 'signature'],
      charset: 'UTF-8',
      urlEncode: true,
      timestampTolerance: 300000,
      nonceCacheTTL: 600000,
      checkNonce: false,
    }
    this.options = { ...this.defaultOptions, ...options }
    this.nonceCache = new Map()
  }

  /**
   * 检查nonce防止重放攻击
   */
  checkNonce(nonce, ttl = this.options.nonceCacheTTL) {
    const now = Date.now()
    const cachedTimestamp = this.nonceCache.get(nonce)

    if (cachedTimestamp && now - cachedTimestamp < ttl) {
      throw new Error('请求重复')
    }

    this.cleanupNonceCache(ttl)
    this.nonceCache.set(nonce, now)
  }

  /**
   * 生成签名（主方法）
   */
  generate(data, secret, customOptions = {}) {
    const options = { ...this.options, ...customOptions }

    let processedData = this.cloneAndFilter(data, options)
    processedData = this.sortObject(processedData)
    const stringToSign = this.buildQueryString(processedData, options)
    const finalString = `${stringToSign}&timestamp=${options.timestamp}&nonce=${options.nonce}${secret}`

    return this.md5(finalString)
  }

  /**
   * 生成32位随机串
   */
  generateNonce() {
    const chars = '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ'
    let nonce = ''
    for (let i = 0; i < 32; i++) {
      nonce += chars.charAt(Math.floor(Math.random() * chars.length))
    }
    return nonce
  }

  /**
   * 哈希函数
   */
  async hash(data, secret) {
    const options = { ...this.options }
    let processedData = this.cloneAndFilter(data, options)
    processedData = this.sortObject(processedData)
    const stringToSign = this.buildQueryString(processedData, options)

    if (window.crypto && window.crypto.subtle) {
      const encoder = new TextEncoder()
      const dataBuffer = encoder.encode(stringToSign)
      const keyBuffer = encoder.encode(secret)

      try {
        const cryptoKey = await window.crypto.subtle.importKey(
          'raw',
          keyBuffer,
          { name: 'HMAC', hash: { name: 'SHA-256' } },
          false,
          ['sign'],
        )
        const signature = await window.crypto.subtle.sign(
          'HMAC',
          cryptoKey,
          dataBuffer,
        )
        return [...new Uint8Array(signature)]
          .map((b) => b.toString(16).padStart(2, '0'))
          .join('')
      } catch {
        return this.hmacSha256Fallback(stringToSign, secret)
      }
    }

    return this.hmacSha256Fallback(stringToSign, secret)
  }

  /**
   * 验证签名
   */
  async verify(data, secret, options = {}) {
    const mergedOptions = { ...this.options, ...options }
    const signature = data.signature || data.sign

    if (!signature) {
      return Promise.reject(new Error('签名参数不存在'))
    }

    if (mergedOptions.timestampTolerance > 0) {
      const now = Date.now()
      const timestamp = data.timestamp || 0
      if (Math.abs(now - timestamp) > mergedOptions.timestampTolerance) {
        return Promise.reject(new Error('请求已过期'))
      }
    }

    if (mergedOptions.checkNonce && data.nonce) {
      this.checkNonce(data.nonce, mergedOptions.nonceCacheTTL)
    }

    const expectedSignature = this.generate(data, secret, mergedOptions)
    return Promise.resolve(this.safeCompare(signature, expectedSignature))
  }

  /**
   * 构建查询字符串
   */
  buildQueryString(obj, options, prefix = '') {
    const parts = []

    for (const [key, value] of Object.entries(obj)) {
      const fullKey = prefix ? `${prefix}[${key}]` : key

      if (value && typeof value === 'object' && !Array.isArray(value)) {
        parts.push(this.buildQueryString(value, options, fullKey))
      } else if (Array.isArray(value)) {
        value.forEach((item, index) => {
          if (item && typeof item === 'object') {
            parts.push(
              this.buildQueryString(item, options, `${fullKey}[${index}]`),
            )
          } else {
            const encodedValue = options.urlEncode
              ? encodeURIComponent(this.normalizeString(item, options.charset))
              : this.normalizeString(item, options.charset)
            parts.push(
              `${encodeURIComponent(fullKey)}[${index}]=${encodedValue}`,
            )
          }
        })
      } else {
        const normalizedValue = this.normalizeString(value, options.charset)
        const encodedKey = options.urlEncode
          ? encodeURIComponent(fullKey)
          : fullKey
        const encodedValue = options.urlEncode
          ? encodeURIComponent(normalizedValue)
          : normalizedValue
        parts.push(`${encodedKey}=${encodedValue}`)
      }
    }

    return parts.join('&')
  }

  /**
   * 清理nonce缓存
   */
  cleanupNonceCache(ttl) {
    const now = Date.now()
    for (const [nonce, timestamp] of this.nonceCache.entries()) {
      if (now - timestamp > ttl) {
        this.nonceCache.delete(nonce)
      }
    }
  }

  /**
   * 克隆并过滤数据
   */
  cloneAndFilter(obj, options) {
    if (obj === null || typeof obj !== 'object') {
      return obj
    }

    if (Array.isArray(obj)) {
      return obj
        .map((item) => this.cloneAndFilter(item, options))
        .filter((item) => !options.filterEmpty || !this.isEmpty(item))
    }

    const result = {}

    for (const [key, value] of Object.entries(obj)) {
      if (options.ignoreKeys.includes(key)) {
        continue
      }

      if (options.filterEmpty && this.isEmpty(value)) {
        continue
      }

      const filteredValue = this.cloneAndFilter(value, options)
      if (!options.filterEmpty || !this.isEmpty(filteredValue)) {
        result[key] = filteredValue
      }
    }

    return result
  }

  /**
   * 检查是否为空值
   */
  isEmpty(value) {
    if (value === null || value === undefined) {
      return true
    }

    if (typeof value === 'string' && value.trim() === '') {
      return true
    }

    if (Array.isArray(value) && value.length === 0) {
      return true
    }

    if (typeof value === 'object' && Object.keys(value).length === 0) {
      return true
    }

    return false
  }

  /**
   * MD5哈希（纯JavaScript实现）
   */
  md5(string) {
    function rotateLeft(x, n) {
      return (x << n) | (x >>> (32 - n))
    }

    function addUnsigned(x, y) {
      const x8 = x & 0x80000000
      const y8 = y & 0x80000000
      const x4 = x & 0x40000000
      const y4 = y & 0x40000000
      const result = (x & 0x3fffffff) + (y & 0x3fffffff)
      if (x4 & y4) {
        return result ^ 0x80000000 ^ x8 ^ y8
      }
      if (x4 | y4) {
        if (result & 0x40000000) {
          return result ^ 0xc0000000 ^ x8 ^ y8
        } else {
          return result ^ 0x40000000 ^ x8 ^ y8
        }
      } else {
        return result ^ x8 ^ y8
      }
    }

    function F(x, y, z) {
      return (x & y) | (~x & z)
    }
    function G(x, y, z) {
      return (x & z) | (y & ~z)
    }
    function H(x, y, z) {
      return x ^ y ^ z
    }
    function I(x, y, z) {
      return y ^ (x | ~z)
    }

    function FF(a, b, c, d, x, s, ac) {
      a = addUnsigned(a, addUnsigned(addUnsigned(F(b, c, d), x), ac))
      return addUnsigned(rotateLeft(a, s), b)
    }
    function GG(a, b, c, d, x, s, ac) {
      a = addUnsigned(a, addUnsigned(addUnsigned(G(b, c, d), x), ac))
      return addUnsigned(rotateLeft(a, s), b)
    }
    function HH(a, b, c, d, x, s, ac) {
      a = addUnsigned(a, addUnsigned(addUnsigned(H(b, c, d), x), ac))
      return addUnsigned(rotateLeft(a, s), b)
    }
    function II(a, b, c, d, x, s, ac) {
      a = addUnsigned(a, addUnsigned(addUnsigned(I(b, c, d), x), ac))
      return addUnsigned(rotateLeft(a, s), b)
    }

    function convertToWordArray(str) {
      let wordCount
      const messageLength = str.length
      const temp1 = messageLength + 8
      const temp2 = (temp1 - (temp1 % 64)) / 64
      const numberOfWords = (temp2 + 1) * 16
      const wordArray = new Array(numberOfWords - 1)
      let bytePosition = 0
      let byteCount = 0

      while (byteCount < messageLength) {
        wordCount = (byteCount - (byteCount % 4)) / 4
        bytePosition = (byteCount % 4) * 8
        wordArray[wordCount] = wordArray[wordCount] | (str.charCodeAt(byteCount) << bytePosition)
        byteCount++
      }

      wordCount = (byteCount - (byteCount % 4)) / 4
      bytePosition = (byteCount % 4) * 8
      wordArray[wordCount] = wordArray[wordCount] | (0x80 << bytePosition)
      wordArray[numberOfWords - 2] = messageLength << 3
      wordArray[numberOfWords - 1] = messageLength >>> 29

      return wordArray
    }

    function wordToHex(value) {
      let hex = ''
      const byte = 0xff
      for (let i = 0; i <= 3; i++) {
        hex += ((value >>> (i * 8)) & byte).toString(16).padStart(2, '0')
      }
      return hex
    }

    const utf8Str = unescape(encodeURIComponent(string))
    const x = convertToWordArray(utf8Str)

    let a = 0x67452301
    let b = 0xefcdab89
    let c = 0x98badcfe
    let d = 0x10325476

    const S11 = 7
    const S12 = 12
    const S13 = 17
    const S14 = 22
    const S21 = 5
    const S22 = 9
    const S23 = 14
    const S24 = 20
    const S31 = 4
    const S32 = 11
    const S33 = 16
    const S34 = 23
    const S41 = 6
    const S42 = 10
    const S43 = 15
    const S44 = 21

    for (let k = 0; k < x.length; k += 16) {
      const AA = a
      const BB = b
      const CC = c
      const DD = d

      a = FF(a, b, c, d, x[k] || 0, S11, 0xd76aa478)
      d = FF(d, a, b, c, x[k + 1] || 0, S12, 0xe8c7b756)
      c = FF(c, d, a, b, x[k + 2] || 0, S13, 0x242070db)
      b = FF(b, c, d, a, x[k + 3] || 0, S14, 0xc1bdceee)
      a = FF(a, b, c, d, x[k + 4] || 0, S11, 0xf57c0faf)
      d = FF(d, a, b, c, x[k + 5] || 0, S12, 0x4787c62a)
      c = FF(c, d, a, b, x[k + 6] || 0, S13, 0xa8304613)
      b = FF(b, c, d, a, x[k + 7] || 0, S14, 0xfd469501)
      a = FF(a, b, c, d, x[k + 8] || 0, S11, 0x698098d8)
      d = FF(d, a, b, c, x[k + 9] || 0, S12, 0x8b44f7af)
      c = FF(c, d, a, b, x[k + 10] || 0, S13, 0xffff5bb1)
      b = FF(b, c, d, a, x[k + 11] || 0, S14, 0x895cd7be)
      a = FF(a, b, c, d, x[k + 12] || 0, S11, 0x6b901122)
      d = FF(d, a, b, c, x[k + 13] || 0, S12, 0xfd987193)
      c = FF(c, d, a, b, x[k + 14] || 0, S13, 0xa679438e)
      b = FF(b, c, d, a, x[k + 15] || 0, S14, 0x49b40821)

      a = GG(a, b, c, d, x[k + 1] || 0, S21, 0xf61e2562)
      d = GG(d, a, b, c, x[k + 6] || 0, S22, 0xc040b340)
      c = GG(c, d, a, b, x[k + 11] || 0, S23, 0x265e5a51)
      b = GG(b, c, d, a, x[k] || 0, S24, 0xe9b6c7aa)
      a = GG(a, b, c, d, x[k + 5] || 0, S21, 0xd62f105d)
      d = GG(d, a, b, c, x[k + 10] || 0, S22, 0x2441453)
      c = GG(c, d, a, b, x[k + 15] || 0, S23, 0xd8a1e681)
      b = GG(b, c, d, a, x[k + 4] || 0, S24, 0xe7d3fbc8)
      a = GG(a, b, c, d, x[k + 9] || 0, S21, 0x21e1cde6)
      d = GG(d, a, b, c, x[k + 14] || 0, S22, 0xc33707d6)
      c = GG(c, d, a, b, x[k + 3] || 0, S23, 0xf4d50d87)
      b = GG(b, c, d, a, x[k + 8] || 0, S24, 0x455a14ed)
      a = GG(a, b, c, d, x[k + 13] || 0, S21, 0xa9e3e905)
      d = GG(d, a, b, c, x[k + 2] || 0, S22, 0xfcefa3f8)
      c = GG(c, d, a, b, x[k + 7] || 0, S23, 0x676f02d9)
      b = GG(b, c, d, a, x[k + 12] || 0, S24, 0x8d2a4c8a)

      a = HH(a, b, c, d, x[k + 5] || 0, S31, 0xfffa3942)
      d = HH(d, a, b, c, x[k + 8] || 0, S32, 0x8771f681)
      c = HH(c, d, a, b, x[k + 11] || 0, S33, 0x6d9d6122)
      b = HH(b, c, d, a, x[k + 14] || 0, S34, 0xfde5380c)
      a = HH(a, b, c, d, x[k + 1] || 0, S31, 0xa4beea44)
      d = HH(d, a, b, c, x[k + 4] || 0, S32, 0x4bdecfa9)
      c = HH(c, d, a, b, x[k + 7] || 0, S33, 0xf6bb4b60)
      b = HH(b, c, d, a, x[k + 10] || 0, S34, 0xbebfbc70)
      a = HH(a, b, c, d, x[k + 13] || 0, S31, 0x289b7ec6)
      d = HH(d, a, b, c, x[k] || 0, S32, 0xeaa127fa)
      c = HH(c, d, a, b, x[k + 3] || 0, S33, 0xd4ef3085)
      b = HH(b, c, d, a, x[k + 6] || 0, S34, 0x4881d05)
      a = HH(a, b, c, d, x[k + 9] || 0, S31, 0xd9d4d039)
      d = HH(d, a, b, c, x[k + 12] || 0, S32, 0xe6db99e5)
      c = HH(c, d, a, b, x[k + 15] || 0, S33, 0x1fa27cf8)
      b = HH(b, c, d, a, x[k + 2] || 0, S34, 0xc4ac5665)

      a = II(a, b, c, d, x[k] || 0, S41, 0xf4292244)
      d = II(d, a, b, c, x[k + 7] || 0, S42, 0x432aff97)
      c = II(c, d, a, b, x[k + 14] || 0, S43, 0xab9423a7)
      b = II(b, c, d, a, x[k + 5] || 0, S44, 0xfc93a039)
      a = II(a, b, c, d, x[k + 12] || 0, S41, 0x655b59c3)
      d = II(d, a, b, c, x[k + 3] || 0, S42, 0x8f0ccc92)
      c = II(c, d, a, b, x[k + 10] || 0, S43, 0xffeff47d)
      b = II(b, c, d, a, x[k + 1] || 0, S44, 0x85845dd1)
      a = II(a, b, c, d, x[k + 8] || 0, S41, 0x6fa87e4f)
      d = II(d, a, b, c, x[k + 15] || 0, S42, 0xfe2ce6e0)
      c = II(c, d, a, b, x[k + 6] || 0, S43, 0xa3014314)
      b = II(b, c, d, a, x[k + 13] || 0, S44, 0x4e0811a1)
      a = II(a, b, c, d, x[k + 4] || 0, S41, 0xf7537e82)
      d = II(d, a, b, c, x[k + 11] || 0, S42, 0xbd3af235)
      c = II(c, d, a, b, x[k + 2] || 0, S43, 0x2ad7d2bb)
      b = II(b, c, d, a, x[k + 9] || 0, S44, 0xeb86d391)

      a = addUnsigned(a, AA)
      b = addUnsigned(b, BB)
      c = addUnsigned(c, CC)
      d = addUnsigned(d, DD)
    }

    return (wordToHex(a) + wordToHex(b) + wordToHex(c) + wordToHex(d)).toLowerCase()
  }

  /**
   * HMAC-SHA256 降级方案（纯JavaScript实现）
   */
  hmacSha256Fallback(message, key) {
    const hash = (str) => {
      return this.sha256(str)
    }

    const blockSize = 64
    let keyBytes = key

    if (key.length > blockSize) {
      keyBytes = hash(key)
    }

    const ipad = keyBytes.padEnd(blockSize, '\0').split('').map(c => String.fromCharCode(c.charCodeAt(0) ^ 0x36)).join('')
    const opad = keyBytes.padEnd(blockSize, '\0').split('').map(c => String.fromCharCode(c.charCodeAt(0) ^ 0x5c)).join('')

    return hash(opad + hash(ipad + message))
  }

  /**
   * SHA256 哈希（纯JavaScript实现）
   */
  sha256(str) {
    const K = [
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
      0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
      0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
      0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
      0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
      0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ]

    const rotr = (n, x) => (x >>> n) | (x << (32 - n))

    let h0 = 0x6a09e667
    let h1 = 0xbb67ae85
    let h2 = 0x3c6ef372
    let h3 = 0xa54ff53a
    let h4 = 0x510e527f
    let h5 = 0x9b05688c
    let h6 = 0x1f83d9ab
    let h7 = 0x5be0cd19

    const utf8Str = unescape(encodeURIComponent(str))
    const bytes = []
    for (let i = 0; i < utf8Str.length; i++) {
      bytes.push(utf8Str.charCodeAt(i))
    }
    bytes.push(0x80)

    const bitLen = utf8Str.length * 8
    while (bytes.length % 64 !== 56) {
      bytes.push(0)
    }

    for (let i = 7; i >= 0; i--) {
      bytes.push((bitLen >>> (i * 8)) & 0xff)
    }

    for (let i = 0; i < bytes.length; i += 64) {
      const w = []

      for (let t = 0; t < 16; t++) {
        w[t] = (bytes[i + t * 4] << 24) | (bytes[i + t * 4 + 1] << 16) | (bytes[i + t * 4 + 2] << 8) | bytes[i + t * 4 + 3]
      }

      for (let t = 16; t < 64; t++) {
        const s0 = rotr(7, w[t - 15]) ^ rotr(18, w[t - 15]) ^ (w[t - 15] >>> 3)
        const s1 = rotr(17, w[t - 2]) ^ rotr(19, w[t - 2]) ^ (w[t - 2] >>> 10)
        w[t] = (w[t - 16] + s0 + w[t - 7] + s1) >>> 0
      }

      let a = h0
      let b = h1
      let c = h2
      let d = h3
      let e = h4
      let f = h5
      let g = h6
      let h = h7

      for (let t = 0; t < 64; t++) {
        const S1 = rotr(6, e) ^ rotr(11, e) ^ rotr(25, e)
        const ch = (e & f) ^ (~e & g)
        const temp1 = (h + S1 + ch + K[t] + w[t]) >>> 0
        const S0 = rotr(2, a) ^ rotr(13, a) ^ rotr(22, a)
        const maj = (a & b) ^ (a & c) ^ (b & c)
        const temp2 = (S0 + maj) >>> 0

        h = g
        g = f
        f = e
        e = (d + temp1) >>> 0
        d = c
        c = b
        b = a
        a = (temp1 + temp2) >>> 0
      }

      h0 = (h0 + a) >>> 0
      h1 = (h1 + b) >>> 0
      h2 = (h2 + c) >>> 0
      h3 = (h3 + d) >>> 0
      h4 = (h4 + e) >>> 0
      h5 = (h5 + f) >>> 0
      h6 = (h6 + g) >>> 0
      h7 = (h7 + h) >>> 0
    }

    const hex = (n) => n.toString(16).padStart(8, '0')
    return hex(h0) + hex(h1) + hex(h2) + hex(h3) + hex(h4) + hex(h5) + hex(h6) + hex(h7)
  }

  /**
   * 字符串规范化
   */
  normalizeString(str, charset) {
    if (str === null || str === undefined) {
      return ''
    }

    let result = String(str)
    result = result.replaceAll(/[\u0000-\u0009\v\f\u000E-\u001F\u007F]/g, '')
    result = result.replaceAll(/\r\n|\r/g, '\n')

    if (charset !== 'UTF-8') {
      console.warn(`字符编码转换: ${charset} -> UTF-8`)
    }

    return result
  }

  /**
   * 安全字符串比较
   */
  safeCompare(a, b) {
    if (a.length !== b.length) {
      return false
    }

    let result = 0
    for (let i = 0; i < a.length; i++) {
      result |= a.charCodeAt(i) ^ b.charCodeAt(i)
    }

    return result === 0
  }

  /**
   * 排序对象（递归）
   */
  sortObject(obj) {
    if (obj === null || typeof obj !== 'object') {
      return obj
    }

    if (Array.isArray(obj)) {
      return obj.map((item) => this.sortObject(item))
    }

    const sorted = {}
    Object.keys(obj)
      .sort((a, b) => a.localeCompare(b, undefined, { sensitivity: 'base' }))
      .forEach((key) => {
        sorted[key] = this.sortObject(obj[key])
      })

    return sorted
  }
}

export const encrypt = new OptimizedSignature()