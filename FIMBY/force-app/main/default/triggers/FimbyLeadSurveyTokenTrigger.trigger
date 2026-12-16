/**
 * @description Stamps Survey_Token__c on Church_Outreach Leads before insert/update.
 */
trigger FimbyLeadSurveyTokenTrigger on Lead (before insert, before update) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            FimbyChurchSurveyController.stampSurveyTokens(Trigger.new);
        } else if (Trigger.isUpdate) {
            FimbyChurchSurveyController.stampSurveyTokens(Trigger.new);
        }
    }
}
