trigger AccountTrigger on Account (before insert, before update) {
    switch on Trigger.operationType {
        when BEFORE_INSERT {
            AccountTriggerHandler.onBeforeInsert(Trigger.new);
        }
        when BEFORE_UPDATE {
            AccountTriggerHandler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}