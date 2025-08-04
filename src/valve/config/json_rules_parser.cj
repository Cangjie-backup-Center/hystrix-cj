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
 
package hystrix_cj.valve.config

import std.fs.*
import std.io.*
import std.collection.ArrayList
import stdx.serialization.serialization.*
import stdx.encoding.json.*
import hystrix_cj.valve.processors.tps.TpsRule
import hystrix_cj.valve.processors.threads.ThreadsRule
import hystrix_cj.valve.processors.call_exception.CallExceptionRule
import hystrix_cj.valve.processors.average_response_time.AverageResponseTimeRule
import std.reflect.*
import hystrix_cj.valve.log.Logger
import hystrix_cj.valve.standard.AbstractRule

public class JsonRulesParser {
    let logger:Logger = Logger.getLogger()

    public func parse(configFilePath: String): ArrayList<AbstractRule> {
        var rules = ArrayList<AbstractRule>()
        try{
            let filePath: Path = Path(configFilePath)
            if(!exists(filePath)){
                logger.error("config file ${configFilePath} not exists")
            }
            let file = File(filePath, Read)
            let allBytes: Array<Byte> = readToEnd(file)
            let context = String.fromUtf8(allBytes)
            
            let jsonValue: JsonValue = JsonValue.fromStr(context)
            let dataModel = DataModel.fromJson(jsonValue)
            let jsonConfigRoot = JsonConfigRoot.deserialize(dataModel)
            
            this.toRules(rules,jsonConfigRoot)
        }catch (e:Exception) {
            logger.error(e.message)
        }
        return rules
    }

    private func toRules(rules:ArrayList<AbstractRule>,jsonConfigRoot:JsonConfigRoot):ArrayList<AbstractRule>{

        if(jsonConfigRoot.rules.isNone()){
            logger.warn("config file is empty")
            return rules
        }
        var configRules:ArrayList<JsonConfigResource> =jsonConfigRoot.rules.getOrThrow()
        for(rule in configRules){
            var resource:Option<String> = rule.resource
            if(resource.isNone()){
                logger.warn("can not find resource name")
                continue
            }
            if(rule.tpsRule.isSome()){
                this.putTpsRule(rules,resource.getOrThrow(),rule.tpsRule.getOrThrow())
            }
            if(rule.threadsRule.isSome()){
                this.putThreadsRule(rules,resource.getOrThrow(),rule.threadsRule.getOrThrow())
            }
            if(rule.callExceptionRule.isSome()){
                this.putCallExceptionRule(rules,resource.getOrThrow(),rule.callExceptionRule.getOrThrow())
            }
            if(rule.averageResponseTimeRule.isSome()){
                this.putAverageResponseTimeRule(rules,resource.getOrThrow(),rule.averageResponseTimeRule.getOrThrow())
            }

        }

        return rules
    }

    private func putTpsRule(rules:ArrayList<AbstractRule>,resource:String, tpsRuleConfig:JsonConfigTpsRule):Unit{

        if(tpsRuleConfig.count.isNone()){
            logger.warn("ThreadsRule, count configuration not found")
            return 
        }

        var tpsRule:TpsRule = TpsRule()
        tpsRule.resource = resource
        tpsRule.statisticalSecond = tpsRuleConfig.statisticalSecond
        tpsRule.count = tpsRuleConfig.count.getOrThrow()
        rules.add(tpsRule)
    }

    private func putThreadsRule(rules:ArrayList<AbstractRule>,resource:String, threadsRuleConfig:JsonConfigThreadsRule ):Unit{

        var threadsRule:ThreadsRule= ThreadsRule()
        threadsRule.resource = resource
        if(threadsRuleConfig.maxThreads.isNone()){
            logger.warn("ThreadsRule, maxThreads iconfiguration not found")
            return
        }
        threadsRule.maxThreads = threadsRuleConfig.maxThreads
        rules.add(threadsRule)
    }

    private func putCallExceptionRule(rules:ArrayList<AbstractRule>,resource:String, callExceptionRuleConfig:JsonConfigCallExceptionRule):Unit{
        if(callExceptionRuleConfig.count.isNone()){
            logger.warn("ExceptionRuleConfig, count configuration not found")
            return;
        }
        var callExceptionRule:CallExceptionRule=CallExceptionRule()
        callExceptionRule.resource = resource
        callExceptionRule.statisticalSecond = callExceptionRuleConfig.statisticalSecond
        callExceptionRule.count = callExceptionRuleConfig.count
        callExceptionRule.durationSecond = callExceptionRuleConfig.durationSecond
        rules.add(callExceptionRule)
    }

    private func putAverageResponseTimeRule(rules:ArrayList<AbstractRule>,resource:String, averageResponseTimeRuleConfig:JsonConfigAverageResponseTimeRule):Unit{
  
        if(averageResponseTimeRuleConfig.minRequest.isNone()){
            logger.warn("AverageResponseTimeRule, minRequest configuration not found")
            return;
        }

        var averageResponseTimeRule:AverageResponseTimeRule = AverageResponseTimeRule()
        averageResponseTimeRule.resource =resource
        averageResponseTimeRule.statisticalSecond = averageResponseTimeRuleConfig.statisticalSecond
        averageResponseTimeRule.avgTimeMillisecond = averageResponseTimeRuleConfig.avgTimeMillisecond
        averageResponseTimeRule.durationSecond = averageResponseTimeRuleConfig.durationSecond
        averageResponseTimeRule.minRequest = averageResponseTimeRuleConfig.minRequest.getOrThrow()
        rules.add(averageResponseTimeRule)

    }
}