/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package hystrix_cj.valve.manager


import std.collection.*


import std.io.{OutputStream, ByteBuffer, BufferedOutputStream}
import std.env.*
import std.console.Console
import hystrix_cj.valve.log.Logger
import hystrix_cj.valve.config.JsonRulesParser
import hystrix_cj.valve.standard.AbstractRule

/**
规则管理器
定义的规则对象需要调用此类的putRule才会生效
*/
public class RuleManager{
    private static let logger:Logger = Logger.getLogger()

    //key是资源名称，value是规则列表
    private static var _ruleResourceMap: HashMap<String,ArrayList<AbstractRule>> = HashMap<String,ArrayList<AbstractRule>>()

    public static func putRule(rule: AbstractRule) :Unit{
        var ruleResourceName:String = rule.resource
        logger.debug("put rule:"+rule.toString())
        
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

            ruleList.add(rule)
        }else{ //如果该资源还没有配置，新建一个list
            var ruleList: ArrayList<AbstractRule> = ArrayList<AbstractRule>()
            ruleList.add(rule)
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

        var parser = JsonRulesParser()
        var ruleList:ArrayList<AbstractRule> = parser.parse(filePath)
        if(ruleList.isEmpty()){
            logger.warn("There is no valid configuration in the file ${filePath}")
        }
        for(rule in ruleList){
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