/**
 * @description Tests for FimbyChurchSurveyController (token, anonymous, unsub, stamp).
 */
@IsTest
private class FimbyChurchSurveyControllerTest {
    @TestSetup
    static void setupData() {
        Lead leadRow = new Lead(
            FirstName = 'Rhian',
            LastName = 'Walker',
            Company = 'St. Andrew\'s-Wesley United Church',
            Email = 'church-survey-test@example.com',
            FIMBY_Lead_Type__c = 'Church_Outreach'
        );
        insert leadRow;
    }

    private static Lead getLead() {
        return [
            SELECT Id, FirstName, Company, Survey_Token__c, HasOptedOutOfEmail
            FROM Lead
            WHERE Email = 'church-survey-test@example.com'
            LIMIT 1
        ];
    }

    @IsTest
    static void stampTokenOnInsert() {
        Lead leadRow = getLead();
        System.assert(String.isNotBlank(leadRow.Survey_Token__c), 'Token should stamp on insert');
    }

    @IsTest
    static void getSurveyContext_validToken() {
        Lead leadRow = getLead();
        Test.startTest();
        Map<String, Object> ctx = FimbyChurchSurveyController.getSurveyContext(leadRow.Survey_Token__c);
        Test.stopTest();
        System.assertEquals(false, ctx.get('anonymous'));
        System.assertEquals('Rhian', ctx.get('firstName'));
        System.assertEquals('St. Andrew\'s-Wesley United Church', ctx.get('churchName'));
        System.assertEquals('c***@example.com', ctx.get('maskedEmail'));
    }

    @IsTest
    static void getSurveyContext_invalidTokenIsAnonymous() {
        Test.startTest();
        Map<String, Object> ctx = FimbyChurchSurveyController.getSurveyContext('not-a-real-token');
        Test.stopTest();
        System.assertEquals(true, ctx.get('anonymous'));
    }

    @IsTest
    static void submitSurvey_withToken() {
        Lead leadRow = getLead();
        String payload = JSON.serialize(new Map<String, Object>{
            'neighbourFamiliarity' => 'Well enough to wave and chat',
            'howWordReaches' => new List<String>{ 'It mostly happens out of sight' },
            'everydayLifeBarriers' => new List<String>{
                'Busy lives, with little time at home',
                'Not sure, we haven\'t talked about it'
            },
            'howPeopleFindWayIn' => new List<String>{ 'A friend or neighbour invited them' },
            'stayingBarriers' => new List<String>{ 'They want a low-pressure way to belong first' },
            'approachesTried' => new List<String>{ 'Not yet' },
            'approachesOutcome' => 'Still figuring it out.',
            'lookingForNewWays' => 'Open to ideas',
            'kingdomHopeNotice' => 'People would know each other by name on the block.',
            'wantsCall' => true,
            'wantsFimbyInfo' => false,
            'wantsResults' => true
        });
        Test.startTest();
        Map<String, Object> result = FimbyChurchSurveyController.submitSurvey(
            leadRow.Survey_Token__c,
            payload
        );
        Test.stopTest();
        System.assertEquals(true, result.get('success'));
        Church_Survey_Response__c response = [
            SELECT Lead__c, Everyday_Life_Barriers__c, Approaches_Tried__c, Kingdom_Hope_Notice__c, Wants_Call__c
            FROM Church_Survey_Response__c
            WHERE Lead__c = :leadRow.Id
            LIMIT 1
        ];
        System.assertEquals(leadRow.Id, response.Lead__c);
        System.assertEquals('Not sure, we haven\'t talked about it', response.Everyday_Life_Barriers__c);
        System.assertEquals('Not yet', response.Approaches_Tried__c);
        System.assertEquals(
            'People would know each other by name on the block.',
            response.Kingdom_Hope_Notice__c
        );
        System.assertEquals(true, response.Wants_Call__c);
    }

    @IsTest
    static void submitSurvey_anonymous() {
        String payload = JSON.serialize(new Map<String, Object>{
            'neighbourFamiliarity' => 'Honestly, we\'re not sure',
            'lookingForNewWays' => 'Not right now'
        });
        Test.startTest();
        Map<String, Object> result = FimbyChurchSurveyController.submitSurvey(null, payload);
        Test.stopTest();
        System.assertEquals(true, result.get('success'));
        Integer count = [
            SELECT COUNT()
            FROM Church_Survey_Response__c
            WHERE Lead__c = null
        ];
        System.assert(count >= 1, 'Anonymous response should insert');
    }

    @IsTest
    static void submitSurvey_blankPayloadFails() {
        Boolean threw = false;
        Test.startTest();
        try {
            FimbyChurchSurveyController.submitSurvey(null, '');
        } catch (AuraHandledException e) {
            threw = true;
        }
        Test.stopTest();
        System.assert(threw, 'Blank payload should throw');
    }

    @IsTest
    static void unsubscribe_setsOptOut() {
        Lead leadRow = getLead();
        Test.startTest();
        Map<String, Object> result = FimbyChurchSurveyController.unsubscribe(leadRow.Survey_Token__c);
        Test.stopTest();
        System.assertEquals(true, result.get('success'));
        Lead refreshed = getLead();
        System.assertEquals(true, refreshed.HasOptedOutOfEmail);
        // Idempotent
        Map<String, Object> again = FimbyChurchSurveyController.unsubscribe(leadRow.Survey_Token__c);
        System.assertEquals(true, again.get('success'));
    }

    @IsTest
    static void unsubscribe_invalidTokenStillSucceeds() {
        Test.startTest();
        Map<String, Object> result = FimbyChurchSurveyController.unsubscribe('missing');
        Test.stopTest();
        System.assertEquals(true, result.get('success'));
    }

    private static String contactPayload(String email, String name, Boolean wantsCall) {
        return JSON.serialize(new Map<String, Object>{
            'neighbourFamiliarity' => 'By name and by story',
            'wantsCall' => wantsCall,
            'wantsResults' => false,
            'wantsFimbyInfo' => false,
            'contactEmail' => email,
            'contactName' => name
        });
    }

    @IsTest
    static void submitSurvey_changedContactCreatesRespondentLead() {
        Lead invited = getLead();
        Test.startTest();
        FimbyChurchSurveyController.submitSurvey(
            invited.Survey_Token__c,
            contactPayload('Pat.Lee@example.org', 'Pat Lee', true)
        );
        Test.stopTest();

        Lead respondent = [
            SELECT Id, FirstName, LastName, Email, Company, LeadSource, FIMBY_Lead_Type__c
            FROM Lead
            WHERE Email = 'pat.lee@example.org'
            LIMIT 1
        ];
        System.assertEquals('Pat', respondent.FirstName);
        System.assertEquals('Lee', respondent.LastName);
        System.assertEquals('Survey Respondent', respondent.LeadSource);
        System.assertEquals(invited.Company, respondent.Company);
        System.assertEquals(null, respondent.FIMBY_Lead_Type__c, 'Must stay out of church outreach waves');

        Church_Survey_Response__c response = [
            SELECT Lead__c, Respondent_Lead__c, Contact_Email__c, Contact_Name__c
            FROM Church_Survey_Response__c
            WHERE Respondent_Lead__c = :respondent.Id
            LIMIT 1
        ];
        System.assertEquals(invited.Id, response.Lead__c);
        System.assertEquals('pat.lee@example.org', response.Contact_Email__c);
        System.assertEquals('Pat Lee', response.Contact_Name__c);
    }

    @IsTest
    static void submitSurvey_reusesLeadWithSameEmail() {
        Lead invited = getLead();
        Test.startTest();
        FimbyChurchSurveyController.submitSurvey(
            invited.Survey_Token__c,
            contactPayload('pat.lee@example.org', 'Pat Lee', true)
        );
        FimbyChurchSurveyController.submitSurvey(
            invited.Survey_Token__c,
            contactPayload('PAT.LEE@example.org', 'Pat Lee', true)
        );
        Test.stopTest();
        System.assertEquals(
            1,
            [SELECT COUNT() FROM Lead WHERE Email = 'pat.lee@example.org'],
            'Same email should not create a second Lead'
        );
    }

    @IsTest
    static void submitSurvey_sameEmailAsInvitedLeadCreatesNothing() {
        Lead invited = getLead();
        Test.startTest();
        FimbyChurchSurveyController.submitSurvey(
            invited.Survey_Token__c,
            contactPayload('church-survey-test@example.com', 'Rhian Walker', true)
        );
        Test.stopTest();
        Church_Survey_Response__c response = [
            SELECT Respondent_Lead__c
            FROM Church_Survey_Response__c
            WHERE Lead__c = :invited.Id
            LIMIT 1
        ];
        System.assertEquals(null, response.Respondent_Lead__c);
    }

    @IsTest
    static void submitSurvey_anonymousContactUsesPlaceholderCompany() {
        Test.startTest();
        FimbyChurchSurveyController.submitSurvey(
            null,
            contactPayload('someone@example.net', 'Cher', true)
        );
        Test.stopTest();
        Lead respondent = [
            SELECT LastName, FirstName, Company, LeadSource
            FROM Lead
            WHERE Email = 'someone@example.net'
            LIMIT 1
        ];
        System.assertEquals('Cher', respondent.LastName);
        System.assertEquals(null, respondent.FirstName);
        System.assertEquals('[Not provided]', respondent.Company);
        System.assertEquals('Survey Respondent', respondent.LeadSource);
    }

    @IsTest
    static void submitSurvey_noFollowUpTickedSkipsLead() {
        Test.startTest();
        FimbyChurchSurveyController.submitSurvey(
            null,
            contactPayload('quiet@example.net', 'Quiet Person', false)
        );
        Test.stopTest();
        System.assertEquals(0, [SELECT COUNT() FROM Lead WHERE Email = 'quiet@example.net']);
    }

    @IsTest
    static void submitSurvey_invalidEmailFails() {
        Boolean threw = false;
        Test.startTest();
        try {
            FimbyChurchSurveyController.submitSurvey(null, contactPayload('not-an-email', 'X', true));
        } catch (AuraHandledException e) {
            threw = true;
        }
        Test.stopTest();
        System.assert(threw, 'Bad email should throw');
    }

    @IsTest
    static void stampTokenOnUpdateWhenBlank() {
        Lead leadRow = getLead();
        leadRow.Survey_Token__c = null;
        Test.startTest();
        update leadRow;
        Test.stopTest();
        Lead refreshed = getLead();
        System.assert(String.isNotBlank(refreshed.Survey_Token__c), 'Update should re-stamp blank token');
    }
}
