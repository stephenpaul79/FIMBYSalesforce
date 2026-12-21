import { LightningElement } from 'lwc';
import SV_DOVE from '@salesforce/resourceUrl/SV_Dove';

export default class FimbySurveyHeader extends LightningElement {
    logoUrl = SV_DOVE;

    connectedCallback() {
        try {
            document.documentElement.setAttribute('data-theme', 'light');
            document.documentElement.style.colorScheme = 'light';
        } catch {
            // Light lock is best-effort on the guest page.
        }
    }
}
