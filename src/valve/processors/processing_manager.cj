package valve.processors

from std import collection.*

import valve.processors.threads.ThreadsProcessor
import valve.processors.tps.TPSProcessor
import valve.processors.call_exception.CallExceptionProcessor
import valve.processors.average_response_time.AverageResponseTimeProcessor

public class ProcessingManager{
    // key为规则rule_key, value为处理类
    private static var _ruleProcessorMap: HashMap<String,ProcessorInterface> = HashMap<String,ProcessorInterface>()

    static init(){
        addProcessor(ThreadsProcessor.THREADS_RULE_KEY,ThreadsProcessor.instance())
        addProcessor(TPSProcessor.RULE_KEY_TPS,TPSProcessor.instance())
        addProcessor(CallExceptionProcessor.RULE_KEY_CALL_EXCEPTION,CallExceptionProcessor.instance())
        addProcessor(AverageResponseTimeProcessor.RULE_KEY_AVERAGE_RESPONSE_TIME,AverageResponseTimeProcessor.instance())
    }

    public static func addProcessor(ruleKey:String,processor:ProcessorInterface){
        _ruleProcessorMap.put(ruleKey,processor)
    }
    
    public static func ruleProcessorMapping(ruleKey :String):Option<ProcessorInterface>{
        var processor = _ruleProcessorMap.get(ruleKey)
        return processor
    }
}