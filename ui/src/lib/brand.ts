export const isBloodCal = import.meta.env?.VITE_BLOODCAL === '1';
export const appName = isBloodCal ? 'BloodCal' : 'OmaCal';
