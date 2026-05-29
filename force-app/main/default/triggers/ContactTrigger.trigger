trigger ContactTrigger on Contact (before insert, before update) {
    switch on Trigger.operationType {
        when BEFORE_INSERT {
            ContactTriggerHandler.onBeforeInsert(Trigger.new);
        }
        when BEFORE_UPDATE {
            ContactTriggerHandler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}