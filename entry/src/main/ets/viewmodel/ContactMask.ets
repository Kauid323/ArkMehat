export function maskPhone(phone: string): string {
  const digits = phone.replace(/\D/g, '');
  if (digits.length < 8) {
    return '****';
  }
  return digits.slice(0, 3) + '****' + digits.slice(-4);
}

export function maskEmail(email: string): string {
  const at = email.lastIndexOf('@');
  if (at <= 0 || at === email.length - 1) {
    return '****';
  }
  const local = Array.from(email.slice(0, at));
  return (local.length > 1 ? local[0] : '') + '***' + email.slice(at);
}
