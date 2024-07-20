package valve.statistics
from std import sync.*
public class ResourceStorage{
    private static let _counter:HashMap<String, RuleStorage> = HashMap<String, RuleStorage>()

    public static func getResourceCounter(resoureceName:String,ruleKey:String):HashMap<String, Any>{
        var resourceCounterOption = _counter.get(resoureceName)
        if(resourceCounterOption.isSome()){
            var ruleStorage:RuleStorage = resourceCounterOption.getOrThrow()
            return ruleStorage.getRuleCounter(ruleKey)
        }else{
            var resourceCounter = RuleStorage()
            _counter.put(resoureceName,resourceCounter)
            return resourceCounter.getRuleCounter(ruleKey)
        }
        return HashMap<String, Any>()
    }
}

class RuleStorage{
    private let _counter:HashMap<String, HashMap<String, Any>> = HashMap<String, HashMap<String, Any>>()   //key为规则id

    public func getRuleCounter(ruleKey:String):HashMap<String, Any>{
        var counterOption = _counter.get(ruleKey)
        if(counterOption.isSome()){
            return counterOption.getOrThrow()
        }else{
            var counter = HashMap<String, Any>()
            _counter.put(ruleKey,counter)
            return counter
        }
        return HashMap<String, Any>()
    }
}