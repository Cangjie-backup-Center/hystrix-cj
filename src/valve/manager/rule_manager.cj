package valve.manager

from std import collection.*
from std import log.*
from std import console.Console
import valve.standard.AbstractRule
import valve.config.XmlRulesParser

/**
规则管理器
定义的规则对象需要调用此类的putRule才会生效
*/
public class RuleManager{
    private static let logger: SimpleLogger = SimpleLogger("RuleManager", LogLevel.INFO, Console.stdOut)
    //key是资源名称，value是规则列表
    private static var _ruleResourceMap: HashMap<String,ArrayList<AbstractRule>> = HashMap<String,ArrayList<AbstractRule>>()

    public static func putRule(rule: AbstractRule) :Unit{
        var ruleResourceName:String = rule.resource
        logger.info("put rule:"+rule.toString())
        if(_ruleResourceMap.contains(ruleResourceName)){   //资源配置已存在
            var ruleList: ArrayList<AbstractRule> = _ruleResourceMap[ruleResourceName]
            for(i in 0..ruleList.size){        //先检查是否有相同ruleKey，存在就覆盖
                var iterRule = ruleList[i]
                if(iterRule.ruleKey == rule.ruleKey){
                    ruleList[i] = rule
                    return
                }
            }
            /**

            对于同一资源，相同类型的规则只有最后添加的会生效，不同类型的规则会同时生效
            比如，对于同一资源，同时添加两条ThreadsRule规则，后一条会覆盖前一条
            添加一条ThreadsRule规则和一条TPSRule规则，两条会同时生效

            熔断降级功能在执行过程中规则是每次执行都会到这里获取，所以如果在运行过程中添加规则可以立即生效
            */

            ruleList.append(rule)
        }else{ //如果该资源还没有配置，新建一个list
            var ruleList: ArrayList<AbstractRule> = ArrayList<AbstractRule>()
            ruleList.append(rule)
            _ruleResourceMap[ruleResourceName] = ruleList
        }
    }

    /**
    * 批量添加规则
    */
    public static func putRuleList(rules: ArrayList<AbstractRule>) :Unit{
        for(rule in rules){
            putRule(rule)
        }
    }

    /**
    * 加载规则配置文件
    */
    public static func loadFromConfigFile(filePath:String) :Unit{
        let paser = XmlRulesParser()
        let rules:ArrayList<AbstractRule> = paser.parse(filePath)
        logger.info("Number of rules read from the configuration file: ${rules.size}")
        for (rule in rules) {
            putRule(rule)
        }
    }


    public static func getRuleList(rule:String):Option<ArrayList<AbstractRule>>{
        if(_ruleResourceMap.contains(rule)){
            return Some(_ruleResourceMap[rule])
        }else{
            return None
        }
    }
}