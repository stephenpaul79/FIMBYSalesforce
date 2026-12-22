import { LightningElement, track } from 'lwc';
import getSurveyContext from '@salesforce/apex/FimbyChurchSurveyController.getSurveyContext';
import submitSurvey from '@salesforce/apex/FimbyChurchSurveyController.submitSurvey';
import unsubscribe from '@salesforce/apex/FimbyChurchSurveyController.unsubscribe';
import FIMBY_PLAY_FEATURE from '@salesforce/resourceUrl/FIMBY_Play_Feature';
import ICONS from '@salesforce/resourceUrl/Icons';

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

const OTHER_FIELD = {
    howWordReaches: 'howWordReachesOther',
    everydayLifeBarriers: 'everydayLifeBarriersOther',
    howPeopleFindWayIn: 'howPeopleFindWayInOther',
    stayingBarriers: 'stayingBarriersOther',
    approachesTried: 'approachesTriedOther',
    lookingForNewWays: 'lookingForNewWaysOther',
    neighbourFamiliarity: 'neighbourFamiliarityNote'
};

const STEPS = [
    { id: 'intro', kind: 'intro' },
    {
        id: 'q1',
        kind: 'single',
        field: 'neighbourFamiliarity',
        prompt: 'How well do you think most of your people know the neighbours on their street or in their building?',
        options: FAMILIARITY,
        noteTrigger: 'It varies a lot',
        noteLabel: 'Optional note'
    },
    {
        id: 'q2',
        kind: 'multi',
        field: 'howWordReaches',
        prompt: 'When one of your people and a neighbour share something (a meal, a ride, a borrowed tool), how does word of it usually reach you?',
        options: HOW_WORD
    },
    {
        id: 'q3',
        kind: 'multi',
        field: 'everydayLifeBarriers',
        prompt: 'What gets in the way of your people and their neighbours sharing everyday life more often (borrowing, lending, asking, offering)?',
        options: BARRIERS
    },
    {
        id: 'q4',
        kind: 'multi',
        field: 'howPeopleFindWayIn',
        prompt: 'When people outside your church find their way in, what usually starts it?',
        options: FIND_WAY
    },
    {
        id: 'q5',
        kind: 'multi',
        field: 'stayingBarriers',
        prompt: 'Once someone starts coming, what most often makes it hard for them to stay?',
        options: STAYING
    },
    {
        id: 'q6a',
        kind: 'multi',
        field: 'approachesTried',
        prompt: 'Have you tried anything to encourage relationships between your people and their neighbours?',
        options: APPROACHES
    },
    {
        id: 'q6b',
        kind: 'text',
        field: 'approachesOutcome',
        prompt: 'How did it go? What worked, and what didn\'t?',
        optional: true
    },
    {
        id: 'q7',
        kind: 'single',
        field: 'lookingForNewWays',
        prompt: 'Are you looking for new ways to encourage relationships between your people and their neighbours?',
        options: LOOKING,
        noteTrigger: 'Other',
        noteLabel: 'Other'
    },
    {
        id: 'q8',
        kind: 'text',
        field: 'kingdomHopeNotice',
        prompt:
            'If your neighbourhood looked a little more like the kingdom of God, what\'s one thing you\'d notice?',
        optional: true
    },
    { id: 'optin', kind: 'optin' }
];

const QUESTION_COUNT = 9;

export default class FimbyChurchSurvey extends LightningElement {
    @track mode = 'loading';
    @track errorMessage = '';
    @track firstName = '';
    @track churchName = '';
    @track anonymous = true;
    @track submitting = false;
    @track stepIndex = 0;
    @track modalOpen = false;
    @track modalField = '';
    @track modalLabel = '';
    @track modalDraft = '';
    @track modalMax = 255;
    @track fimbyInfoOpen = false;
    fimbyFeatureUrl = FIMBY_PLAY_FEATURE;
    appStoreBadgeUrl = `${ICONS}/app-store-badge.png`;
    googlePlayBadgeUrl = `${ICONS}/google-play-badge.png`;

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
    @track kingdomHopeNotice = '';
    @track lookingForNewWays = '';
    @track lookingForNewWaysOther = '';
    @track wantsCall = false;
    @track wantsFimbyInfo = false;
    @track wantsResults = false;
    @track maskedEmail = '';
    @track contactEditing = false;
    @track contactName = '';
    @track contactEmail = '';

    _token = '';
    _modalTrigger = null;
    _modalNeedsFocus = false;
    _textNeedsFill = false;
    _fimbyInfoTrigger = null;
    _fimbyInfoNeedsFocus = false;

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
    get currentStep() {
        return STEPS[this.stepIndex] || STEPS[0];
    }
    get isIntro() {
        return this.currentStep.kind === 'intro';
    }
    get isSingleStep() {
        return this.currentStep.kind === 'single';
    }
    get isMultiStep() {
        return this.currentStep.kind === 'multi';
    }
    get isTextStep() {
        return this.currentStep.kind === 'text';
    }
    get isOptin() {
        return this.currentStep.kind === 'optin';
    }
    get isLastStep() {
        return this.stepIndex === STEPS.length - 1;
    }
    get showBack() {
        return this.stepIndex > 0;
    }
    get showProgress() {
        return this.stepIndex > 0;
    }
    get skipOutcomeStep() {
        return (this.approachesTried || []).includes('Not yet');
    }
    get visibleQuestionCount() {
        return this.skipOutcomeStep ? QUESTION_COUNT - 1 : QUESTION_COUNT;
    }
    get questionNumber() {
        if (this.stepIndex <= 0) {
            return 0;
        }
        let number = this.stepIndex;
        if (this.skipOutcomeStep && this.stepIndex > 7) {
            number -= 1;
        }
        if (number > this.visibleQuestionCount) {
            return this.visibleQuestionCount;
        }
        return number;
    }
    get progressLabel() {
        if (this.isOptin) {
            return 'Last step';
        }
        return `Question ${this.questionNumber} of ${this.visibleQuestionCount}`;
    }
    get progressValue() {
        if (this.isOptin) {
            return 100;
        }
        return Math.round((this.questionNumber / this.visibleQuestionCount) * 100);
    }
    get progressStyle() {
        return `width: ${this.progressValue}%`;
    }
    get greeting() {
        if (this.anonymous) {
            return 'Thanks for sharing a bit about your congregation and its neighbours.';
        }
        const name = this.firstName || 'friend';
        const church = this.churchName || 'your church';
        return `Hi ${name}, thanks for sharing a bit about ${church} and its neighbours.`;
    }
    get currentPrompt() {
        return this.currentStep.prompt || '';
    }
    get choiceOptions() {
        const step = this.currentStep;
        if (!step.options) {
            return [];
        }
        if (step.kind === 'single') {
            return step.options.map((label) => ({
                label,
                value: label,
                checked: this[step.field] === label
            }));
        }
        const selected = this[step.field] || [];
        return step.options.map((label) => ({
            label,
            value: label,
            checked: selected.includes(label)
        }));
    }
    get optionsClass() {
        const count = (this.currentStep.options || []).length;
        return count >= 4 ? 'choice-grid choice-grid--two' : 'choice-grid';
    }
    get noteSummary() {
        const step = this.currentStep;
        if (!step.noteTrigger) {
            return '';
        }
        const field = OTHER_FIELD[step.field];
        return field ? this[field] : '';
    }
    get showNoteLink() {
        const step = this.currentStep;
        if (!step.noteTrigger) {
            return false;
        }
        if (step.kind === 'single') {
            return this[step.field] === step.noteTrigger;
        }
        return (this[step.field] || []).includes('Other');
    }
    get noteLinkLabel() {
        return this.noteSummary ? 'Edit note' : 'Add a note';
    }
    get otherSummary() {
        const field = OTHER_FIELD[this.currentStep.field];
        if (!field || this.currentStep.noteTrigger) {
            return '';
        }
        return this[field] || '';
    }
    get showOtherLink() {
        return this.currentStep.kind === 'multi' && (this[this.currentStep.field] || []).includes('Other');
    }
    get otherLinkLabel() {
        return this.otherSummary ? 'Edit other' : 'Add other';
    }
    get textCharCount() {
        const field = this.currentStep.field;
        if (!field || !this.isTextStep) {
            return 0;
        }
        return (this[field] || '').length;
    }
    get textCharCountClass() {
        const len = this.textCharCount;
        if (len >= 500) {
            return 'character-count at-limit';
        }
        if (len >= 450) {
            return 'character-count near-limit';
        }
        return 'character-count';
    }
    get modalCount() {
        return (this.modalDraft || '').length;
    }
    get nextLabel() {
        if (this.isIntro) {
            return 'Begin';
        }
        return 'Next';
    }
    get submitDisabled() {
        return this.submitting;
    }
    get showNext() {
        return !this.isLastStep;
    }
    get showContactBlock() {
        return this.isOptin && (this.wantsCall || this.wantsResults || this.wantsFimbyInfo);
    }
    get hasKnownEmail() {
        return !!this.maskedEmail;
    }
    get showContactSummary() {
        return this.hasKnownEmail && !this.contactEditing;
    }
    get showContactForm() {
        return !this.hasKnownEmail || this.contactEditing;
    }
    get showContactCancel() {
        return this.hasKnownEmail && this.contactEditing;
    }
    get contactFormLead() {
        return this.hasKnownEmail
            ? 'Who should we reach instead? Add their name and email.'
            : 'So we know where to send it, please add your name and email.';
    }

    connectedCallback() {
        this._lockLightMode();
        this._onWindowKeydown = (event) => {
            if (event.key === 'Escape' && this.fimbyInfoOpen) {
                event.preventDefault();
                this._closeFimbyInfo();
            }
        };
        window.addEventListener('keydown', this._onWindowKeydown);
        const params = new URLSearchParams(window.location.search);
        this._token = params.get('t') || '';
        if (params.get('unsub') === '1') {
            this._runUnsubscribe();
            return;
        }
        this._loadContext();
    }

    disconnectedCallback() {
        if (this._onWindowKeydown) {
            window.removeEventListener('keydown', this._onWindowKeydown);
        }
    }

    renderedCallback() {
        if (this.modalOpen && this._modalNeedsFocus) {
            const field = this.template.querySelector('.note-modal textarea');
            if (field) {
                field.value = this.modalDraft || '';
                field.focus();
                this._modalNeedsFocus = false;
            }
        }
        if (this.isTextStep && this._textNeedsFill) {
            const field = this.currentStep.field;
            const textArea = this.template.querySelector('#survey-text');
            if (textArea && field) {
                textArea.value = this[field] || '';
                this._textNeedsFill = false;
            }
        }
        if (this.fimbyInfoOpen && this._fimbyInfoNeedsFocus) {
            const closeBtn = this.template.querySelector('.fimby-info-close');
            if (closeBtn) {
                closeBtn.focus();
                this._fimbyInfoNeedsFocus = false;
            }
        }
        this.template.host.classList.toggle('modal-open', this.modalOpen || this.fimbyInfoOpen);
        if (this._pendingSmoothScroll) {
            this._pendingSmoothScroll = false;
            // Let the new question paint first so the upward scroll is visible.
            requestAnimationFrame(() => {
                requestAnimationFrame(() => this._runSmoothScrollToTop());
            });
        }
    }

    _lockLightMode() {
        try {
            document.documentElement.setAttribute('data-theme', 'light');
            document.documentElement.style.colorScheme = 'light';
        } catch {
            // Light lock is best-effort on the guest page.
        }
    }

    async _loadContext() {
        try {
            const ctx = await getSurveyContext({ token: this._token || null });
            this.anonymous = ctx.anonymous === true;
            this.firstName = ctx.firstName || '';
            this.churchName = ctx.churchName || '';
            this.maskedEmail = ctx.maskedEmail || '';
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

    handleBack() {
        if (this.stepIndex > 0) {
            this.stepIndex = this._adjacentStepIndex(-1);
            this.errorMessage = '';
            this._textNeedsFill = this.isTextStep;
            this._scrollToTop();
        }
    }

    handleNext() {
        if (this.stepIndex < STEPS.length - 1) {
            if (this.currentStep.field === 'approachesTried' && this.skipOutcomeStep) {
                this.approachesOutcome = '';
            }
            this.stepIndex = this._adjacentStepIndex(1);
            this.errorMessage = '';
            this._textNeedsFill = this.isTextStep;
            this._scrollToTop();
        }
    }

    _scrollToTop() {
        this._pendingSmoothScroll = true;
    }

    _runSmoothScrollToTop() {
        try {
            const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
            const behavior = reduceMotion ? 'auto' : 'smooth';
            window.scrollTo({ top: 0, left: 0, behavior });
            const scrollers = [
                document.scrollingElement,
                document.documentElement,
                document.body,
                document.querySelector('main')
            ];
            scrollers.forEach((el) => {
                if (el && typeof el.scrollTo === 'function' && el.scrollTop > 0) {
                    el.scrollTo({ top: 0, left: 0, behavior });
                }
            });
        } catch {
            // Scroll reset is best-effort on the guest page.
        }
    }

    _adjacentStepIndex(direction) {
        let next = this.stepIndex + direction;
        const step = STEPS[next];
        if (step && step.kind === 'text' && this.skipOutcomeStep) {
            next += direction;
        }
        return next;
    }

    handleSingle(event) {
        const field = this.currentStep.field;
        this[field] = event.target.value;
        const trigger = this.currentStep.noteTrigger;
        const noteField = OTHER_FIELD[field];
        if (trigger && this[field] !== trigger && noteField) {
            this[noteField] = '';
            return;
        }
        if (trigger && this[field] === trigger) {
            this._openNoteModal(noteField, this.currentStep.noteLabel || 'Note');
        }
    }

    handleMulti(event) {
        const field = this.currentStep.field;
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
        if (field === 'approachesTried' && next.includes('Not yet')) {
            this.approachesOutcome = '';
        }
        const otherField = OTHER_FIELD[field];
        if (otherField && !next.includes('Other')) {
            this[otherField] = '';
        }
        if (value === 'Other' && event.target.checked) {
            this._openNoteModal(otherField, 'Other');
        }
    }

    handleTextInput(event) {
        const field = this.currentStep.field;
        if (field) {
            this[field] = event.target.value;
        }
    }

    handleCheckbox(event) {
        const field = event.target.dataset.field;
        this[field] = event.target.checked;
    }

    handleContactChange() {
        this.contactEditing = true;
    }

    handleContactCancel() {
        this.contactEditing = false;
        this.contactName = '';
        this.contactEmail = '';
        this.errorMessage = '';
    }

    handleContactInput(event) {
        const field = event.target.dataset.field;
        this[field] = event.target.value;
    }

    handleOpenNote() {
        const step = this.currentStep;
        const field = OTHER_FIELD[step.field];
        this._openNoteModal(field, step.noteLabel || 'Other');
    }

    handleOpenOther() {
        const field = OTHER_FIELD[this.currentStep.field];
        this._openNoteModal(field, 'Other');
    }

    handleModalInput(event) {
        this.modalDraft = event.target.value;
    }

    handleModalSave() {
        const fieldEl = this.template.querySelector('.note-modal textarea');
        const draft = fieldEl ? fieldEl.value : this.modalDraft;
        if (this.modalField) {
            this[this.modalField] = (draft || '').trim();
        }
        this._closeNoteModal();
    }

    handleModalCancel() {
        this._closeNoteModal();
    }

    handleModalKeydown(event) {
        if (event.key === 'Escape') {
            event.preventDefault();
            this._closeNoteModal();
        }
    }

    handleModalBackdrop(event) {
        if (event.target === event.currentTarget) {
            this._closeNoteModal();
        }
    }

    stopModalClick(event) {
        event.stopPropagation();
    }

    handleFimbyExplain(event) {
        event.preventDefault();
        event.stopPropagation();
        if (this.fimbyInfoOpen) {
            return;
        }
        this._openFimbyInfo(event.currentTarget);
    }

    handleFimbyInfoKeydown(event) {
        if (event.key === 'Escape') {
            event.preventDefault();
            this._closeFimbyInfo();
        }
    }

    handleFimbyInfoBackdrop(event) {
        if (event.target === event.currentTarget) {
            this._closeFimbyInfo();
        }
    }

    handleFimbyInfoClose() {
        this._closeFimbyInfo();
    }

    _openFimbyInfo(trigger) {
        this._fimbyInfoTrigger = trigger || this.template.activeElement;
        this.fimbyInfoOpen = true;
        this._fimbyInfoNeedsFocus = true;
    }

    _closeFimbyInfo() {
        this.fimbyInfoOpen = false;
        const trigger = this._fimbyInfoTrigger;
        this._fimbyInfoTrigger = null;
        if (trigger && typeof trigger.focus === 'function') {
            trigger.focus();
        }
    }

    _openNoteModal(field, label) {
        if (!field) {
            return;
        }
        this._modalTrigger = this.template.activeElement;
        this.modalField = field;
        this.modalLabel = label;
        this.modalDraft = this[field] || '';
        this.modalMax = 255;
        this.modalOpen = true;
        this._modalNeedsFocus = true;
    }

    _closeNoteModal() {
        this.modalOpen = false;
        this.modalField = '';
        this.modalDraft = '';
        const trigger = this._modalTrigger;
        this._modalTrigger = null;
        if (trigger && typeof trigger.focus === 'function') {
            trigger.focus();
        }
    }

    handleSubmit(event) {
        event.preventDefault();
        this._doSubmit();
    }

    _contactIssue() {
        if (!this.showContactBlock || !this.showContactForm) {
            return '';
        }
        const email = (this.contactEmail || '').trim();
        if (!email) {
            return this.hasKnownEmail
                ? 'Please add the email you would like us to use, or choose Keep this email.'
                : 'Please add an email so we can reach you.';
        }
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
            return 'That email address does not look quite right. Please check it and try again.';
        }
        return '';
    }

    async _doSubmit() {
        this.errorMessage = '';
        const contactIssue = this._contactIssue();
        if (contactIssue) {
            this.errorMessage = contactIssue;
            this._scrollToTop();
            return;
        }
        const sendContact = this.showContactBlock && this.showContactForm;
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
            kingdomHopeNotice: this.kingdomHopeNotice || null,
            wantsCall: this.wantsCall,
            wantsFimbyInfo: this.wantsFimbyInfo,
            wantsResults: this.wantsResults,
            contactName: sendContact ? (this.contactName || '').trim() || null : null,
            contactEmail: sendContact ? (this.contactEmail || '').trim() || null : null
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
