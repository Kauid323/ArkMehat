export const encode: (schema: string, value: Object) => Uint8Array;
export const decode: (schema: string, bytes: Uint8Array, target?: Object, image?: (url: string, name: string) => string) => Object;
