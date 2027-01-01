const origin = window.location.origin;

export const environment = {
    production: false,
    kontoServiceUrl: `${origin}/backend/konto`,
    benachrichtigungServiceUrl: `${origin}/backend/benachrichtigung`
};