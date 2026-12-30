const wsProtocol = window.location.protocol === 'https:' ? 'wss' : 'ws';
export const SOCKET_URL = `${wsProtocol}://${window.location.host}/jprdy/api/`;
export const BASE_URL = '/jprdy/api';
