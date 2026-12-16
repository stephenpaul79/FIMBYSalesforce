import { LightningElement, track } from 'lwc';
import getSurveyContext from '@salesforce/apex/FimbyChurchSurveyController.getSurveyContext';
import submitSurvey from '@salesforce/apex/FimbyChurchSurveyController.submitSurvey';
import unsubscribe from '@salesforce/apex/FimbyChurchSurveyController.unsubscribe';

const FAMILIARITY = [
    'By name and by story',
    'Well enough to wave and chat',
    'Barely, mostly in passing',
    'It varies a lot',
    'Honestly, we\'re not sure'
];
const HOW_WORD = [
    'Stories shared in a small group or gathering',
    'Mentioned in conversation with a pastor or staff',
    'Shared in a prayer request or praise',
    'Posted online or in a group chat',
    'We celebrate it publicly (announcements, testimonies)',
    'It mostly happens out of sight',
    'Other'
];
const BARRIERS = [
    'Not knowing neighbours well enough to ask or offer',
    'Feeling awkward about asking for anything',
    'Not wanting to seem pushy or like they have an agenda',
    'Busy lives, with little time at home',
    'Not knowing what neighbours might need or have to share',
    'Safety or privacy concerns',
    'Apartment or condo living makes it harder to meet',
    'Not sure, we haven\'t talked about it',
    'Other'
];
const FIND_WAY = [
    'A friend or neighbour invited them',
    'A neighbour from our church was there for them in a hard season',
    'Their lives regularly crossed paths with someone from our church',
    'An event, program, or community meal',
    'They found us online',
    'A life change (move, new baby, loss, crisis)',
    'They walked in on their own',
    'We don\'t really know',
    'Other'
];
const STAYING = [
    'No clear next step after Sunday',
    'Follow-up depends on who notices, so it\'s uneven',
    'Hard to find a group that fits',
    'They want a low-pressure way to belong first',
    'Time, childcare, or distance',
    'Friendships don\'t form beyond the gathering',
    'We don\'t really know',
    'Other'
];
const APPROACHES = [
    'Block parties or street gatherings',
    'A neighbourhood-focused campaign or teaching series (e.g. The Art of Neighboring)',
    'Small groups organized by neighbourhood',
    'Facebook, WhatsApp, or Nextdoor groups',
    'Meal trains or sign-up sheets',
    'A tool or lending library',
    'Community meals open to neighbours',
    'Not yet',
    'Other'
];
const LOOKING = ['Yes, actively', 'Open to ideas', 'Not right now', 'Other'];

const EXCLUSIVE = {
    everydayLifeBarriers: 'Not sure, we haven\'t talked about it',
    howPeopleFindWayIn: 'We don\'t really know',
    stayingBarriers: 'We don\'t really know',
    approachesTried: 'Not yet'
};

export default class FimbyChurchSurvey extends LightningElement {
    @track mode = 'loading';
    @track errorMessage = '';
    @track firstName = '';
    @track churchName = '';
    @track anonymous = true;
    @track submitting = false;

    @track neighbourFamiliarity = '';
    @track neighbourFamiliarityNote = '';
    @track howWordReaches = [];
    @track howWordReachesOther = '';
    @track everydayLifeBarriers = [];
    @track everydayLifeBarriersOther = '';
    @track howPeopleFindWayIn = [];
    @track howPeopleFindWayInOther = '';
    @track stayingBarriers = [];
    @track stayingBarriersOther = '';
    @track approachesTried = [];
    @track approachesTriedOther = '';
    @track approachesOutcome = '';
    @track lookingForNewWays = '';
    @track lookingForNewWaysOther = '';
    @track wantsCall = false;
    @track wantsFimbyInfo = false;
    @track wantsResults = false;

    _token = '';

    _multiOptions(list, field) {
        const selected = this[field] || [];
        return list.map((label) => ({
            label,
            value: label,
            checked: selected.includes(label)
        }));
    }

    get familiarityOptions() {
        return FAMILIARITY.map((label) => ({
            label,
            value: label,
            checked: this.neighbourFamiliarity === label
        }));
    }
    get howWordOptions() {
        return this._multiOptions(HOW_WORD, 'howWordReaches');
    }
    get barrierOptions() {
        return this._multiOptions(BARRIERS, 'everydayLifeBarriers');
    }
    get findWayOptions() {
        return this._multiOptions(FIND_WAY, 'howPeopleFindWayIn');
    }
    get stayingOptions() {
        return this._multiOptions(STAYING, 'stayingBarriers');
    }
    get approachesOptions() {
        return this._multiOptions(APPROACHES, 'approachesTried');
    }
    get lookingOptions() {
        return LOOKING.map((label) => ({
            label,
            value: label,
            checked: this.lookingForNewWays === label
        }));
    }

    get showLoading() {
        return this.mode === 'loading';
    }
    get showForm() {
        return this.mode === 'form';
    }
    get showThanks() {
        return this.mode === 'thanks';
    }
    get showUnsub() {
        return this.mode === 'unsub';
    }
    get showVariesNote() {
        return this.neighbourFamiliarity === 'It varies a lot';
    }
    get showHowWordOther() {
        return this.howWordReaches.includes('Other');
    }
    get showBarriersOther() {
        return this.everydayLifeBarriers.includes('Other');
    }
    get showFindWayOther() {
        return this.howPeopleFindWayIn.includes('Other');
    }
    get showStayingOther() {
        return this.stayingBarriers.includes('Other');
    }
    get showApproachesOther() {
        return this.approachesTried.includes('Other');
    }
    get showLookingOther() {
        return this.lookingForNewWays === 'Other';
    }
    get outcomeCount() {
        return (this.approachesOutcome || '').length;
    }
    get greeting() {
        if (this.anonymous) {
            return 'Thanks for sharing a bit about your congregation and its neighbours.';
        }
        const name = this.firstName || 'friend';
        const church = this.churchName || 'your church';
        return `Hi ${name}, thanks for sharing a bit about ${church} and its neighbours.`;
    }
    get submitDisabled() {
        return this.submitting;
    }

    connectedCallback() {
        const params = new URLSearchParams(window.location.search);
        this._token = params.get('t') || '';
        if (params.get('unsub') === '1') {
            this._runUnsubscribe();
            return;
        }
        this._loadContext();
    }

    async _loadContext() {
        try {
            const ctx = await getSurveyContext({ token: this._token || null });
            this.anonymous = ctx.anonymous === true;
            this.firstName = ctx.firstName || '';
            this.churchName = ctx.churchName || '';
            this.mode = 'form';
        } catch {
            this.anonymous = true;
            this.mode = 'form';
        }
    }

    async _runUnsubscribe() {
        this.mode = 'loading';
        try {
            await unsubscribe({ token: this._token || null });
            this.mode = 'unsub';
        } catch {
            this.mode = 'unsub';
        }
    }

    handleFamiliarity(event) {
        this.neighbourFamiliarity = event.target.value;
        if (this.neighbourFamiliarity !== 'It varies a lot') {
            this.neighbourFamiliarityNote = '';
        }
    }

    handleLooking(event) {
        this.lookingForNewWays = event.target.value;
        if (this.lookingForNewWays !== 'Other') {
            this.lookingForNewWaysOther = '';
        }
    }

    handleText(event) {
        const field = event.target.dataset.field;
        this[field] = event.target.value;
    }

    handleCheckbox(event) {
        const field = event.target.dataset.field;
        this[field] = event.target.checked;
    }

    handleMulti(event) {
        const field = event.target.dataset.field;
        const value = event.target.value;
        const exclusive = EXCLUSIVE[field];
        let next = [...(this[field] || [])];
        if (event.target.checked) {
            if (exclusive && value === exclusive) {
                next = [exclusive];
            } else {
                next = next.filter((item) => item !== exclusive);
                if (!next.includes(value)) {
                    next.push(value);
                }
            }
        } else {
            next = next.filter((item) => item !== value);
        }
        this[field] = next;
        if (field === 'howWordReaches' && !next.includes('Other')) {
            this.howWordReachesOther = '';
        }
        if (field === 'everydayLifeBarriers' && !next.includes('Other')) {
            this.everydayLifeBarriersOther = '';
        }
        if (field === 'howPeopleFindWayIn' && !next.includes('Other')) {
            this.howPeopleFindWayInOther = '';
        }
        if (field === 'stayingBarriers' && !next.includes('Other')) {
            this.stayingBarriersOther = '';
        }
        if (field === 'approachesTried' && !next.includes('Other')) {
            this.approachesTriedOther = '';
        }
    }

    handleSubmit(event) {
        event.preventDefault();
        this._doSubmit();
    }

    async _doSubmit() {
        this.errorMessage = '';
        this.submitting = true;
        const payload = {
            neighbourFamiliarity: this.neighbourFamiliarity || null,
            neighbourFamiliarityNote: this.neighbourFamiliarityNote || null,
            howWordReaches: this.howWordReaches,
            howWordReachesOther: this.howWordReachesOther || null,
            everydayLifeBarriers: this.everydayLifeBarriers,
            everydayLifeBarriersOther: this.everydayLifeBarriersOther || null,
            howPeopleFindWayIn: this.howPeopleFindWayIn,
            howPeopleFindWayInOther: this.howPeopleFindWayInOther || null,
            stayingBarriers: this.stayingBarriers,
            stayingBarriersOther: this.stayingBarriersOther || null,
            approachesTried: this.approachesTried,
            approachesTriedOther: this.approachesTriedOther || null,
            approachesOutcome: this.approachesOutcome || null,
            lookingForNewWays: this.lookingForNewWays || null,
            lookingForNewWaysOther: this.lookingForNewWaysOther || null,
            wantsCall: this.wantsCall,
            wantsFimbyInfo: this.wantsFimbyInfo,
            wantsResults: this.wantsResults
        };
        try {
            await submitSurvey({
                token: this._token || null,
                payloadJson: JSON.stringify(payload)
            });
            this.mode = 'thanks';
        } catch (e) {
            this.errorMessage =
                e?.body?.message ||
                e?.message ||
                'We could not save your answers just now. Please try again.';
        } finally {
            this.submitting = false;
        }
    }
}
