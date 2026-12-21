import { LightningElement } from 'lwc';

export default class FimbySurveyHeader extends LightningElement {
    connectedCallback() {
        try {
            document.documentElement.setAttribute('data-theme', 'light');
            document.documentElement.style.colorScheme = 'light';
        } catch {
            // Light lock is best-effort on the guest page.
        }
    }
}
