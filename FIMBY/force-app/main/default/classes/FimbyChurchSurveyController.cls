/**
 * @description Guest-callable controller for the Church Connection Survey on
 * Experience Cloud. Tokenized Leads get a personalized greeting; blank/invalid
 * tokens submit anonymously. Rate-limits submit and unsubscribe by client key.
 */
public without sharing class FimbyChurchSurveyController {
    private static final Integer MAX_OTHER = 255;
    private static final Integer MAX_OUTCOME = 500;
    private static final Integer RATE_WINDOW_MINUTES = 60;
    private static final Integer RATE_MAX = 10;
    private static final String LEAD_TYPE_CHURCH = 'Church_Outreach';
    private static final String LEAD_SOURCE_RESPONDENT = 'Survey Respondent';

    private static final Set<String> EXCLUSIVE_BARRIERS = new Set<String>{
        'Not sure, we haven\'t talked about it'
    };
    private static final Set<String> EXCLUSIVE_FIND_WAY = new Set<String>{
        'We don\'t really know'
    };
    private static final Set<String> EXCLUSIVE_STAYING = new Set<String>{
        'We don\'t really know'
    };
    private static final Set<String> EXCLUSIVE_APPROACHES = new Set<String>{
        'Not yet'
    };

    /**
     * @description Returns display first name and church (Company) for a token.
     * @param token Survey_Token__c value from the URL
     * @return Map with keys anonymous (Boolean), firstName, churchName
     */
    @AuraEnabled
    public static Map<String, Object> getSurveyContext(String token) {
        Map<String, Object> result = new Map<String, Object>{
            'anonymous' => true,
            'firstName' => null,
            'churchName' => null,
            'maskedEmail' => null
        };
        try {
            Lead leadRow = findLeadByToken(token);
            if (leadRow == null) {
                return result;
            }
            result.put('anonymous', false);
            result.put('firstName', leadRow.FirstName);
            result.put('churchName', leadRow.Company);
            result.put('maskedEmail', maskEmail(leadRow.Email));
            return result;
        } catch (Exception e) {
            FimbyLogger.error('FimbyChurchSurveyController', 'getSurveyContext', e);
            return result;
        }
    }

    /**
     * @description Validates payload, inserts Church_Survey_Response__c, updates
     * Campaign Member when a token Lead is present.
     * @param token Survey token (nullable for anonymous)
     * @param payloadJson JSON object of answers
     * @return Map with success and optional message
     */
    @AuraEnabled
    public static Map<String, Object> submitSurvey(String token, String payloadJson) {
        try {
            enforceRateLimit('submit:' + clientKey(token));
            if (String.isBlank(payloadJson)) {
                throw auraError('Something was missing. Please try again.');
            }
            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(payloadJson);
            Lead leadRow = findLeadByToken(token);

            Church_Survey_Response__c response = new Church_Survey_Response__c();
            response.Submitted_At__c = System.now();
            if (leadRow != null) {
                response.Lead__c = leadRow.Id;
            }

            response.Neighbour_Familiarity__c = asString(payload.get('neighbourFamiliarity'));
            response.Neighbour_Familiarity_Note__c = clip(
                asString(payload.get('neighbourFamiliarityNote')),
                MAX_OTHER
            );
            response.How_Word_Reaches__c = multiSelect(
                payload.get('howWordReaches'),
                null
            );
            response.How_Word_Reaches_Other__c = clip(
                asString(payload.get('howWordReachesOther')),
                MAX_OTHER
            );
            response.Everyday_Life_Barriers__c = multiSelect(
                payload.get('everydayLifeBarriers'),
                EXCLUSIVE_BARRIERS
            );
            response.Everyday_Life_Barriers_Other__c = clip(
                asString(payload.get('everydayLifeBarriersOther')),
                MAX_OTHER
            );
            response.How_People_Find_Way_In__c = multiSelect(
                payload.get('howPeopleFindWayIn'),
                EXCLUSIVE_FIND_WAY
            );
            response.How_People_Find_Way_In_Other__c = clip(
                asString(payload.get('howPeopleFindWayInOther')),
                MAX_OTHER
            );
            response.Staying_Barriers__c = multiSelect(
                payload.get('stayingBarriers'),
                EXCLUSIVE_STAYING
            );
            response.Staying_Barriers_Other__c = clip(
                asString(payload.get('stayingBarriersOther')),
                MAX_OTHER
            );
            response.Approaches_Tried__c = multiSelect(
                payload.get('approachesTried'),
                EXCLUSIVE_APPROACHES
            );
            response.Approaches_Tried_Other__c = clip(
                asString(payload.get('approachesTriedOther')),
                MAX_OTHER
            );
            response.Approaches_Outcome__c = clip(
                asString(payload.get('approachesOutcome')),
                MAX_OUTCOME
            );
            response.Looking_For_New_Ways__c = asString(payload.get('lookingForNewWays'));
            response.Looking_For_New_Ways_Other__c = clip(
                asString(payload.get('lookingForNewWaysOther')),
                MAX_OTHER
            );
            response.Kingdom_Hope_Notice__c = clip(
                asString(payload.get('kingdomHopeNotice')),
                MAX_OUTCOME
            );
            response.Wants_Call__c = asBoolean(payload.get('wantsCall'));
            response.Wants_FIMBY_Info__c = asBoolean(payload.get('wantsFimbyInfo'));
            response.Wants_Results__c = asBoolean(payload.get('wantsResults'));

            String contactEmail = asString(payload.get('contactEmail'));
            if (contactEmail != null) {
                contactEmail = contactEmail.toLowerCase();
                if (!isValidEmail(contactEmail)) {
                    throw auraError('That email address does not look quite right. Please check it and try again.');
                }
                response.Contact_Email__c = contactEmail;
            }
            response.Contact_Name__c = clip(asString(payload.get('contactName')), MAX_OTHER);

            Boolean wantsFollowUp =
                response.Wants_Call__c == true ||
                response.Wants_Results__c == true ||
                response.Wants_FIMBY_Info__c == true;
            if (wantsFollowUp && contactEmail != null) {
                Lead respondent = findOrCreateRespondentLead(
                    leadRow,
                    contactEmail,
                    response.Contact_Name__c
                );
                if (respondent != null) {
                    response.Respondent_Lead__c = respondent.Id;
                }
            }

            insert as system response;

            if (leadRow != null) {
                updateCampaignMemberStatus(leadRow, response);
            }

            return new Map<String, Object>{ 'success' => true };
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (Exception e) {
            FimbyLogger.error('FimbyChurchSurveyController', 'submitSurvey', e);
            throw auraError('We could not save your answers just now. Please try again in a moment.');
        }
    }

    /**
     * @description Opt-out: HasOptedOutOfEmail on the Lead; Campaign Member Unsubscribed.
     * @param token Survey token
     * @return Map with success true (idempotent)
     */
    @AuraEnabled
    public static Map<String, Object> unsubscribe(String token) {
        try {
            enforceRateLimit('unsub:' + clientKey(token));
            Lead leadRow = findLeadByToken(token);
            if (leadRow == null) {
                return new Map<String, Object>{ 'success' => true };
            }
            if (leadRow.HasOptedOutOfEmail != true) {
                leadRow.HasOptedOutOfEmail = true;
                update as system leadRow;
            }
            setCampaignMemberStatus(leadRow.Id, 'Unsubscribed');
            return new Map<String, Object>{ 'success' => true };
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (Exception e) {
            FimbyLogger.error('FimbyChurchSurveyController', 'unsubscribe', e);
            throw auraError('We could not update your preference just now. Please try again.');
        }
    }

    /**
     * @description Stamps Survey_Token__c on Church_Outreach Leads when blank.
     * @param leads Trigger.new Leads
     */
    public static void stampSurveyTokens(List<Lead> leads) {
        if (leads == null || leads.isEmpty()) {
            return;
        }
        for (Lead leadRow : leads) {
            if (leadRow.FIMBY_Lead_Type__c != LEAD_TYPE_CHURCH) {
                continue;
            }
            if (String.isNotBlank(leadRow.Survey_Token__c)) {
                continue;
            }
            leadRow.Survey_Token__c = generateToken();
        }
    }

    private static Lead findLeadByToken(String token) {
        if (String.isBlank(token)) {
            return null;
        }
        List<Lead> rows = [
            SELECT Id, FirstName, Company, Email, HasOptedOutOfEmail, Survey_Token__c
            FROM Lead
            WHERE Survey_Token__c = :token.trim()
              AND FIMBY_Lead_Type__c = :LEAD_TYPE_CHURCH
            WITH SYSTEM_MODE
            LIMIT 1
        ];
        return rows.isEmpty() ? null : rows[0];
    }

    private static void updateCampaignMemberStatus(Lead leadRow, Church_Survey_Response__c response) {
        String statusName = 'Responded';
        if (response.Wants_Call__c == true) {
            statusName = 'Wants Call';
        } else if (response.Wants_FIMBY_Info__c == true) {
            statusName = 'Curious About FIMBY';
        }
        setCampaignMemberStatus(leadRow.Id, statusName);
    }

    private static void setCampaignMemberStatus(Id leadId, String statusName) {
        List<CampaignMember> members = [
            SELECT Id, Status
            FROM CampaignMember
            WHERE LeadId = :leadId
            WITH SYSTEM_MODE
            ORDER BY CreatedDate DESC
            LIMIT 5
        ];
        if (members.isEmpty()) {
            return;
        }
        for (CampaignMember member : members) {
            member.Status = statusName;
        }
        update as system members;
    }

    private static String multiSelect(Object raw, Set<String> exclusiveValues) {
        List<String> values = new List<String>();
        if (raw instanceof List<Object>) {
            for (Object item : (List<Object>) raw) {
                String text = asString(item);
                if (String.isNotBlank(text)) {
                    values.add(text);
                }
            }
        } else if (raw instanceof String) {
            String text = ((String) raw).trim();
            if (String.isNotBlank(text)) {
                values.addAll(text.split(';'));
            }
        }
        if (values.isEmpty()) {
            return null;
        }
        if (exclusiveValues != null) {
            for (String exclusive : exclusiveValues) {
                if (values.contains(exclusive)) {
                    return exclusive;
                }
            }
        }
        return String.join(values, ';');
    }

    private static String asString(Object value) {
        if (value == null) {
            return null;
        }
        String text = String.valueOf(value).trim();
        return String.isBlank(text) ? null : text;
    }

    private static Boolean asBoolean(Object value) {
        if (value == null) {
            return false;
        }
        if (value instanceof Boolean) {
            return (Boolean) value;
        }
        return 'true'.equalsIgnoreCase(String.valueOf(value));
    }

    /**
     * Matches an open Lead by email or creates a Survey Respondent Lead so
     * call/summary follow-ups land where Stephen already works. Returns null
     * when the respondent confirmed the invited Lead's own address.
     */
    private static Lead findOrCreateRespondentLead(Lead invited, String email, String fullName) {
        if (invited != null && String.isNotBlank(invited.Email) && invited.Email.equalsIgnoreCase(email)) {
            return null;
        }
        List<Lead> existing = [
            SELECT Id
            FROM Lead
            WHERE Email = :email
              AND IsConverted = false
            WITH SYSTEM_MODE
            ORDER BY CreatedDate ASC
            LIMIT 1
        ];
        if (!existing.isEmpty()) {
            return existing[0];
        }
        String firstName = null;
        String lastName = 'Survey respondent';
        if (String.isNotBlank(fullName)) {
            String trimmed = fullName.trim();
            Integer space = trimmed.lastIndexOf(' ');
            if (space > 0) {
                firstName = trimmed.substring(0, space).trim();
                lastName = trimmed.substring(space + 1).trim();
            } else {
                lastName = trimmed;
            }
        }
        Lead created = new Lead(
            FirstName = firstName,
            LastName = lastName,
            Email = email,
            Company = invited != null && String.isNotBlank(invited.Company)
                ? invited.Company
                : '[Not provided]',
            LeadSource = LEAD_SOURCE_RESPONDENT,
            Description = 'Added from the Church Connection Survey follow-up options.'
        );
        insert as system created;
        return created;
    }

    private static String maskEmail(String email) {
        if (String.isBlank(email) || !email.contains('@')) {
            return null;
        }
        Integer at = email.lastIndexOf('@');
        if (at < 1) {
            return null;
        }
        return email.substring(0, 1) + '***' + email.substring(at);
    }

    private static Boolean isValidEmail(String email) {
        return Pattern.matches('^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$', email) && email.length() <= 254;
    }

    private static String clip(String value, Integer maxLen) {
        if (value == null) {
            return null;
        }
        return value.length() <= maxLen ? value : value.substring(0, maxLen);
    }

    private static String generateToken() {
        Blob entropy = Crypto.generateAesKey(256);
        return EncodingUtil.convertToHex(entropy).substring(0, 48);
    }

    private static String clientKey(String token) {
        String base = String.isBlank(token) ? 'anon' : token.trim();
        return UserInfo.getUserId() + ':' + base;
    }

    private static void enforceRateLimit(String key) {
        String cacheKey = 'csr_' + String.valueOf(Math.abs(key.hashCode()));
        Integer count = (Integer) FimbyCacheService.get(cacheKey);
        if (count == null) {
            count = 0;
        }
        if (count >= RATE_MAX) {
            throw auraError('Please wait a little before trying again.');
        }
        FimbyCacheService.put(cacheKey, count + 1, RATE_WINDOW_MINUTES * 60);
    }

    private static AuraHandledException auraError(String message) {
        AuraHandledException ex = new AuraHandledException(message);
        ex.setMessage(message);
        return ex;
    }
}
