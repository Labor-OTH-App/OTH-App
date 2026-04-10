// Helper to convert untis date/time to Date object
export function parseUntisDateTime(date: number, time: number): Date {
    const dStr = date.toString(); // 20260112
    const year = parseInt(dStr.substring(0, 4));
    const month = parseInt(dStr.substring(4, 6)) - 1;
    const day = parseInt(dStr.substring(6, 8));

    // time 800 -> 08:00, 1430 -> 14:30
    const hour = Math.floor(time / 100);
    const minute = time % 100;

    return new Date(year, month, day, hour, minute);
}

export function getMonday(d: Date): Date {
    d = new Date(d);
    const day = d.getDay();
    const diff = d.getDate() - day + (day === 0 ? -6 : 1);
    return new Date(d.setDate(diff));
}

export function formatDateToUntis(d: Date): number {
    const y = d.getFullYear();
    const m = (d.getMonth() + 1).toString().padStart(2, '0');
    const day = d.getDate().toString().padStart(2, '0');
    return parseInt(`${y}${m}${day}`);
}

export function formatTimeToUntis(hours: number, minutes: number): number {
    return hours * 100 + minutes;
}

export function formatDateForDisplay(d: Date, locale?: string): string {
    const effectiveLocale = locale || 'de-DE';
    return d.toLocaleDateString(effectiveLocale, { day: '2-digit', month: '2-digit', year: 'numeric' });
}

export function formatTimeForDisplay(hours: number, minutes: number): string {
    return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}`;
}
