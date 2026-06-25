import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'io.ionic.starter',
  appName: 'appArrendatario',
  webDir: 'www',
  server: {
    cleartext: true,
    androidScheme: 'http',
    allowNavigation: ['67.205.172.167'],
  },
  plugins: {
    CapacitorHttp: {
      enabled: true,
    },
  },
};

export default config;
