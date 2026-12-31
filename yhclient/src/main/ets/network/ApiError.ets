export enum ApiErrorKind {
  Network = 'Network',
  Timeout = 'Timeout',
  Http = 'Http',
  Business = 'Business',
  Auth = 'Auth',
  Encode = 'Encode',
  Decode = 'Decode',
  Cancelled = 'Cancelled',
  Unknown = 'Unknown'
}

export class ApiError extends Error {
  readonly kind: ApiErrorKind;
  readonly statusCode: number;
  readonly businessCode: number;

  constructor(kind: ApiErrorKind, message: string, statusCode: number = 0, businessCode: number = 0) {
    super(message);
    this.name = 'ApiError';
    this.kind = kind;
    this.statusCode = statusCode;
    this.businessCode = businessCode;
  }
}
